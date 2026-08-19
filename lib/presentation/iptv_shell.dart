import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/application.dart';
import 'provider_manager_screen.dart';
import 'provider_setup_dialog.dart';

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

  @override
  Widget build(BuildContext context) {
    final providerState = ref.watch(providerControllerProvider);
    final catalogState = ref.watch(catalogControllerProvider);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 800;
        final index = _destination.index;
        final body = _buildBody(context, providerState, catalogState);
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
                    Expanded(child: body),
                  ],
                )
              : body,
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

  Widget _buildBody(
    BuildContext context,
    ProviderApplicationState providerState,
    CatalogState catalogState,
  ) {
    switch (_destination) {
      case IptvDestination.liveTv:
        return _catalogPage(
          context,
          title: 'Live TV',
          query: catalogState.query,
          onSearch: ref.read(catalogControllerProvider.notifier).search,
          children: [
            for (final channel in catalogState.channels)
              ListTile(
                leading: const Icon(Icons.live_tv),
                title: Text(channel.name),
                subtitle: Text(channel.categoryId ?? 'Uncategorized'),
              ),
          ],
          empty: 'Register a provider to load Live TV channels.',
        );
      case IptvDestination.movies:
        return _catalogPage(
          context,
          title: 'Movies',
          query: catalogState.query,
          onSearch: ref.read(catalogControllerProvider.notifier).search,
          children: [
            for (final movie in catalogState.movies)
              ListTile(
                leading: const Icon(Icons.movie),
                title: Text(movie.title),
                subtitle: Text(movie.year?.toString() ?? 'Year unavailable'),
              ),
          ],
          empty: 'Register a provider to load Movies.',
        );
      case IptvDestination.series:
        return _catalogPage(
          context,
          title: 'Series',
          query: catalogState.query,
          onSearch: ref.read(catalogControllerProvider.notifier).search,
          children: [
            for (final series in catalogState.series)
              ListTile(
                leading: const Icon(Icons.tv),
                title: Text(series.title),
                subtitle: Text(series.year?.toString() ?? 'Year unavailable'),
              ),
          ],
          empty: 'Register a provider to load Series.',
        );
      case IptvDestination.epg:
        final entries = ref.watch(epgControllerProvider).entries;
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
          empty: 'Load an authorized local XMLTV source to show EPG entries.',
        );
      case IptvDestination.favorites:
        return _statusPage(
          context,
          title: 'Favorites',
          icon: Icons.favorite_border,
          message: 'The persistence contract and database are verified. Library queries and actions are next.',
        );
      case IptvDestination.history:
        return _statusPage(
          context,
          title: 'History',
          icon: Icons.history,
          message: 'The history schema is verified. Playback event persistence is next.',
        );
      case IptvDestination.settings:
        return _settingsPage(context, providerState);
    }
  }

  Widget _catalogPage(
    BuildContext context, {
    required String title,
    required List<Widget> children,
    required String empty,
    String query = '',
    ValueChanged<String>? onSearch,
  }) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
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

  Widget _statusPage(
    BuildContext context, {
    required String title,
    required IconData icon,
    required String message,
  }) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: Card(
        margin: const EdgeInsets.all(24),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48),
              const SizedBox(height: 16),
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _settingsPage(
    BuildContext context,
    ProviderApplicationState providerState,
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
