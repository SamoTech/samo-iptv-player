import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/application.dart';
import '../core/failures.dart';
import '../domain/models.dart';
import 'catalog_details_dialog.dart';
import 'diagnostics_panel.dart';
import 'player_screen.dart';
import 'provider_manager_screen.dart';
import 'provider_setup_dialog.dart';
import 'provider_dashboard_card.dart';

enum IptvDestination {
  liveTv,
  movies,
  series,
  epg,
  favorites,
  history,
  settings,
}

final class IptvShellScreen extends ConsumerStatefulWidget {
  const IptvShellScreen({super.key});

  @override
  ConsumerState<IptvShellScreen> createState() => _IptvShellScreenState();
}

final class _IptvShellScreenState extends ConsumerState<IptvShellScreen> {
  IptvDestination _destination = IptvDestination.liveTv;
  String? _requestedProviderId;
  final Set<IptvDestination> _requestedLoads = {};
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _hydrateProviders());
  }

  Future<void> _hydrateProviders() async {
    if (!mounted) return;
    try {
      await ref
          .read(providerControllerProvider.notifier)
          .hydrateProviders(factory: ref.read(providerFactoryProvider));
    } on AppFailure {
      // The provider controller exposes the typed failure in its state.
    }
  }

  @override
  Widget build(BuildContext context) {
    final providerState = ref.watch(providerControllerProvider);
    final catalogState = ref.watch(catalogControllerProvider);
    final favoritesState = ref.watch(favoritesControllerProvider);
    final historyState = ref.watch(historyControllerProvider);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 800;
        final index = _destination.index;
        final body = _buildBody(
          context,
          providerState,
          catalogState,
          favoritesState,
          historyState,
        );
        final content = Column(
          children: [
            ProviderDashboardCard(state: providerState),
            Expanded(child: body),
          ],
        );
        return Scaffold(
          appBar: AppBar(
            title: const Text('Samo IPTV Player'),
            actions: [
              if (providerState.activeProviderId != null)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: Text('Provider: ${providerState.activeProviderId}'),
                  ),
                ),
            ],
          ),
          body: wide
              ? Row(
                  children: [
                    NavigationRail(
                      selectedIndex: index,
                      onDestinationSelected: _select,
                      labelType: NavigationRailLabelType.all,
                      destinations: _railDestinations,
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: content),
                  ],
                )
              : content,
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: index,
                  onDestinationSelected: _select,
                  destinations: _barDestinations,
                ),
        );
      },
    );
  }

  void _select(int index) => setState(() {
    _destination = IptvDestination.values[index];
  });

  void _ensureCatalogueLoaded(
    ProviderApplicationState providerState,
    IptvDestination destination,
  ) {
    final providerId = providerState.activeProviderId;
    if (providerId == null) return;
    if (_requestedProviderId != providerId) {
      _requestedProviderId = providerId;
      _requestedLoads.clear();
    }
    if (!_requestedLoads.add(destination)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final controller = ref.read(catalogControllerProvider.notifier);
      try {
        switch (destination) {
          case IptvDestination.liveTv:
            await controller.loadCategories(providerId);
            await controller.loadLive(providerId);
            final channels = ref.read(catalogControllerProvider).channels;
            if (channels.isNotEmpty) {
              await controller.loadEpg(providerId, channels.first.id);
            }
          case IptvDestination.movies:
            await controller.loadMovies(providerId);
          case IptvDestination.series:
            await controller.loadSeries(providerId);
          case IptvDestination.epg:
          case IptvDestination.favorites:
          case IptvDestination.history:
          case IptvDestination.settings:
            break;
        }
      } on AppFailure {
        // The controller exposes the typed failure to the screen state.
      }
    });
  }

  Widget _buildBody(
    BuildContext context,
    ProviderApplicationState providerState,
    CatalogState catalogState,
    FavoritesState favoritesState,
    HistoryState historyState,
  ) {
    switch (_destination) {
      case IptvDestination.liveTv:
        _ensureCatalogueLoaded(providerState, IptvDestination.liveTv);
        return _catalogPage(
          context,
          title: 'Live TV',
          categories: catalogState.categories,
          selectedCategoryId: _selectedCategoryId,
          onCategorySelected: (categoryId) => _selectCategory(
            providerState.activeProviderId!,
            IptvDestination.liveTv,
            categoryId,
          ),
          query: catalogState.query,
          onSearch: ref.read(catalogControllerProvider.notifier).search,
          children: [
            for (final channel in catalogState.channels)
              ListTile(
                leading: const Icon(Icons.live_tv),
                title: Text(channel.name),
                subtitle: Text(channel.categoryId ?? 'Uncategorized'),
                trailing: _favoriteButton(
                  providerId: channel.providerId,
                  itemId: channel.id,
                  itemType: 'channel',
                  favorites: favoritesState.items,
                ),
                onTap: channel.stream == null
                    ? null
                    : () => _playResolved(
                        context,
                        providerId: channel.providerId,
                        contentId: channel.id,
                        itemType: 'channel',
                        stream: channel.stream!,
                      ),
              ),
          ],
          empty: 'Register a provider to load Live TV channels.',
        );
      case IptvDestination.movies:
        _ensureCatalogueLoaded(providerState, IptvDestination.movies);
        return _catalogPage(
          context,
          title: 'Movies',
          categories: catalogState.categories,
          selectedCategoryId: _selectedCategoryId,
          onCategorySelected: (categoryId) => _selectCategory(
            providerState.activeProviderId!,
            IptvDestination.movies,
            categoryId,
          ),
          query: catalogState.query,
          onSearch: ref.read(catalogControllerProvider.notifier).search,
          children: [
            for (final movie in catalogState.movies)
              ListTile(
                leading: const Icon(Icons.movie),
                title: Text(movie.title),
                subtitle: Text(movie.year?.toString() ?? 'Year unavailable'),
                trailing: _favoriteButton(
                  providerId: movie.providerId,
                  itemId: movie.id,
                  itemType: 'movie',
                  favorites: favoritesState.items,
                ),
                onTap: () => showMovieDetailsDialog(context, movie),
              ),
          ],
          empty: 'Register a provider to load Movies.',
        );
      case IptvDestination.series:
        _ensureCatalogueLoaded(providerState, IptvDestination.series);
        return _catalogPage(
          context,
          title: 'Series',
          categories: catalogState.categories,
          selectedCategoryId: _selectedCategoryId,
          onCategorySelected: (categoryId) => _selectCategory(
            providerState.activeProviderId!,
            IptvDestination.series,
            categoryId,
          ),
          query: catalogState.query,
          onSearch: ref.read(catalogControllerProvider.notifier).search,
          children: [
            for (final series in catalogState.series)
              ListTile(
                leading: const Icon(Icons.tv),
                title: Text(series.title),
                subtitle: Text(series.year?.toString() ?? 'Year unavailable'),
                trailing: _favoriteButton(
                  providerId: series.providerId,
                  itemId: series.id,
                  itemType: 'series',
                  favorites: favoritesState.items,
                ),
                onTap: () =>
                    showSeriesDetailsDialog(context, series.providerId, series),
              ),
          ],
          empty: 'Register a provider to load Series.',
        );
      case IptvDestination.epg:
        _ensureCatalogueLoaded(providerState, IptvDestination.liveTv);
        final entries = catalogState.epg;
        return _catalogPage(
          context,
          title: 'EPG',
          children: [
            for (final entry in entries)
              ListTile(
                leading: const Icon(Icons.schedule),
                title: Text(entry.title),
                subtitle: Text('${entry.startsAt} – ${entry.endsAt}'),
              ),
          ],
          empty: providerState.activeProviderId == null
              ? 'Activate a provider to load EPG entries.'
              : 'The active provider returned no EPG entries for the loaded channel.',
        );
      case IptvDestination.favorites:
        _ensureLibraryLoaded(providerState, IptvDestination.favorites);
        return _libraryPage(
          context,
          title: 'Favorites',
          icon: Icons.favorite_border,
          loading: favoritesState.loading,
          error: favoritesState.error?.message,
          empty: 'No favorites for the active provider.',
          children: [
            for (final favorite in favoritesState.items)
              ListTile(
                leading: const Icon(Icons.favorite),
                title: Text(favorite.itemId),
                subtitle: Text(favorite.itemType),
              ),
          ],
        );
      case IptvDestination.history:
        _ensureLibraryLoaded(providerState, IptvDestination.history);
        return _libraryPage(
          context,
          title: 'History',
          icon: Icons.history,
          loading: historyState.loading,
          error: historyState.error?.message,
          empty: 'No playback history for the active provider.',
          children: [
            for (final entry in historyState.items)
              ListTile(
                leading: const Icon(Icons.history),
                title: Text(entry.itemId),
                subtitle: Text(
                  '${entry.itemType} · ${entry.position.inMinutes} min',
                ),
              ),
          ],
        );
      case IptvDestination.settings:
        return _settingsPage(
          context,
          providerState,
          catalogState,
          favoritesState,
          historyState,
        );
    }
  }

  Widget _favoriteButton({
    required String providerId,
    required String itemId,
    required String itemType,
    required List<Favorite> favorites,
  }) {
    final favorite = Favorite(
      providerId: providerId,
      itemId: itemId,
      itemType: itemType,
    );
    final selected = favorites.any(
      (item) =>
          item.providerId == providerId &&
          item.itemId == itemId &&
          item.itemType == itemType,
    );
    return IconButton(
      tooltip: selected ? 'Remove favorite' : 'Add favorite',
      icon: Icon(selected ? Icons.favorite : Icons.favorite_border),
      onPressed: () =>
          ref.read(favoritesControllerProvider.notifier).toggle(favorite),
    );
  }

  Future<void> _playResolved(
    BuildContext context, {
    required String providerId,
    required String contentId,
    required String itemType,
    required Stream stream,
  }) async {
    try {
      final resolved = await ref
          .read(providerApplicationServiceProvider)
          .resolveProviderStream(
            PlaybackRequest(
              providerId: providerId,
              contentId: contentId,
              itemType: itemType,
              stream: stream,
            ),
          );
      if (!context.mounted) return;
      await Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => PlayerScreen(media: resolved)));
    } on AppFailure catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Future<void> _selectCategory(
    String providerId,
    IptvDestination destination,
    String? categoryId,
  ) async {
    setState(() => _selectedCategoryId = categoryId);
    try {
      final controller = ref.read(catalogControllerProvider.notifier);
      switch (destination) {
        case IptvDestination.liveTv:
          await controller.loadLive(providerId, categoryId: categoryId);
        case IptvDestination.movies:
          await controller.loadMovies(providerId, categoryId: categoryId);
        case IptvDestination.series:
          await controller.loadSeries(providerId, categoryId: categoryId);
        case IptvDestination.epg:
        case IptvDestination.favorites:
        case IptvDestination.history:
        case IptvDestination.settings:
          break;
      }
    } on AppFailure {
      // The catalogue controller exposes the typed failure state.
    }
  }

  Widget _catalogPage(
    BuildContext context, {
    required String title,
    required List<Widget> children,
    required String empty,
    List<Category> categories = const [],
    String? selectedCategoryId,
    ValueChanged<String?>? onCategorySelected,
    String query = '',
    ValueChanged<String>? onSearch,
  }) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        if (categories.isNotEmpty) ...[
          const SizedBox(height: 12),
          DropdownButton<String?>(
            value: selectedCategoryId,
            isExpanded: true,
            hint: const Text('All categories'),
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('All categories'),
              ),
              for (final category in categories)
                DropdownMenuItem<String?>(
                  value: category.id,
                  child: Text(category.name),
                ),
            ],
            onChanged: onCategorySelected,
          ),
        ],
        if (onSearch != null) ...[
          const SizedBox(height: 16),
          TextField(
            controller: TextEditingController(text: query),
            onChanged: onSearch,
            decoration: const InputDecoration(
              labelText: 'Search this catalogue',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
          ),
        ],
        const SizedBox(height: 16),
        if (children.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(empty),
            ),
          )
        else
          Card(child: Column(children: children)),
      ],
    );
  }

  void _ensureLibraryLoaded(
    ProviderApplicationState providerState,
    IptvDestination destination,
  ) {
    final providerId = providerState.activeProviderId;
    if (providerId == null || !_requestedLoads.add(destination)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      try {
        if (destination == IptvDestination.favorites) {
          await ref.read(favoritesControllerProvider.notifier).load(providerId);
        } else {
          await ref.read(historyControllerProvider.notifier).load(providerId);
        }
      } on AppFailure {
        // The typed failure is rendered from controller state.
      }
    });
  }

  Widget _libraryPage(
    BuildContext context, {
    required String title,
    required IconData icon,
    required bool loading,
    required String? error,
    required String empty,
    required List<Widget> children,
  }) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      Text(title, style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 16),
      if (loading) const LinearProgressIndicator(),
      if (error != null) ...[
        Card(
          child: ListTile(
            leading: Icon(
              Icons.error_outline,
              color: Theme.of(context).colorScheme.error,
            ),
            title: const Text('Unable to load library data'),
            subtitle: Text(error),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => setState(() {}),
          icon: const Icon(Icons.refresh),
          label: const Text('Retry'),
        ),
      ] else if (children.isEmpty)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Icon(icon),
                const SizedBox(width: 12),
                Expanded(child: Text(empty)),
              ],
            ),
          ),
        )
      else
        Card(child: Column(children: children)),
    ],
  );

  Widget _settingsPage(
    BuildContext context,
    ProviderApplicationState providerState,
    CatalogState catalogState,
    FavoritesState favoritesState,
    HistoryState historyState,
  ) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      Text('Settings', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 16),
      const ListTile(
        leading: Icon(Icons.devices),
        title: Text('Targets'),
        subtitle: Text(
          'Android · iOS · Windows · macOS · Linux · Web scaffolded; native verification is runner-dependent.',
        ),
      ),
      DiagnosticsPanel(
        providerState: providerState,
        catalogState: catalogState,
        favoritesState: favoritesState,
        historyState: historyState,
        playbackState: ref.watch(playbackDiagnosticsProvider),
        onRetry: () => setState(() {}),
      ),
      Card(
        child: ListTile(
          leading: const Icon(Icons.account_tree),
          title: const Text('Provider manager'),
          subtitle: Text(
            '${providerState.providers.length} provider(s) registered in the current session.',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ProviderManagerScreen()),
          ),
        ),
      ),
      Card(
        child: ListTile(
          leading: const Icon(Icons.upload_file),
          title: const Text('Smart Import'),
          subtitle: const Text(
            'Paste, detect, review, validate, add, and health-check M3U, Xtream, or evidence-bounded MAG/Stalker sources.',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => showProviderSetupDialog(context, ref),
        ),
      ),
      const ListTile(
        leading: Icon(Icons.security),
        title: Text('Credential storage'),
        subtitle: Text(
          'Provider credentials use the secure-storage boundary; Web/native platform canaries remain pending.',
        ),
      ),
    ],
  );

  static const _railDestinations = [
    NavigationRailDestination(
      icon: Icon(Icons.live_tv),
      label: Text('Live TV'),
    ),
    NavigationRailDestination(icon: Icon(Icons.movie), label: Text('Movies')),
    NavigationRailDestination(icon: Icon(Icons.tv), label: Text('Series')),
    NavigationRailDestination(icon: Icon(Icons.schedule), label: Text('EPG')),
    NavigationRailDestination(
      icon: Icon(Icons.favorite),
      label: Text('Favorites'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.history),
      label: Text('History'),
    ),
    NavigationRailDestination(
      icon: Icon(Icons.settings),
      label: Text('Settings'),
    ),
  ];

  static const _barDestinations = [
    NavigationDestination(icon: Icon(Icons.live_tv), label: 'Live TV'),
    NavigationDestination(icon: Icon(Icons.movie), label: 'Movies'),
    NavigationDestination(icon: Icon(Icons.tv), label: 'Series'),
    NavigationDestination(icon: Icon(Icons.schedule), label: 'EPG'),
    NavigationDestination(icon: Icon(Icons.favorite), label: 'Favorites'),
    NavigationDestination(icon: Icon(Icons.history), label: 'History'),
    NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
  ];
}
