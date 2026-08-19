import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/application.dart';
import '../core/failures.dart';
import '../domain/models.dart';

Future<void> showMovieDetailsDialog(BuildContext context, Movie movie) async {
  await showDialog<void>(
    context: context,
    builder: (_) => _MovieDetailsDialog(movie: movie),
  );
}

Future<void> showSeriesDetailsDialog(
  BuildContext context,
  String providerId,
  Series series,
) async {
  await showDialog<void>(
    context: context,
    builder: (_) =>
        _SeriesDetailsDialog(providerId: providerId, series: series),
  );
}

final class _MovieDetailsDialog extends StatelessWidget {
  const _MovieDetailsDialog({required this.movie});
  final Movie movie;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(movie.title),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Provider: ${movie.providerId}'),
          if (movie.year != null) Text('Year: ${movie.year}'),
          if (movie.rating != null) Text('Rating: ${movie.rating}'),
          if (movie.plot != null && movie.plot!.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(movie.plot!),
          ],
          const SizedBox(height: 12),
          Text(
            movie.stream == null
                ? 'Stream is unavailable.'
                : 'Stream is available for provider resolution.',
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Close'),
      ),
    ],
  );
}

final class _SeriesDetailsDialog extends ConsumerStatefulWidget {
  const _SeriesDetailsDialog({required this.providerId, required this.series});
  final String providerId;
  final Series series;
  @override
  ConsumerState<_SeriesDetailsDialog> createState() =>
      _SeriesDetailsDialogState();
}

final class _SeriesDetailsDialogState
    extends ConsumerState<_SeriesDetailsDialog> {
  List<Season> _seasons = const [];
  List<Episode> _episodes = const [];
  String? _selectedSeason;
  AppFailure? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSeasons();
  }

  Future<void> _loadSeasons() async {
    try {
      final controller = ref.read(catalogControllerProvider.notifier);
      await controller.loadSeasons(widget.providerId, widget.series.id);
      if (!mounted) return;
      final state = ref.read(catalogControllerProvider);
      setState(() {
        _seasons = state.seasons;
        _selectedSeason = _seasons.isEmpty ? null : _seasons.first.id;
        _loading = false;
      });
      if (_selectedSeason != null) {
        await _loadEpisodes(_selectedSeason!);
      }
    } on AppFailure catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = error;
        });
      }
    }
  }

  Future<void> _loadEpisodes(String seasonId) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref
          .read(catalogControllerProvider.notifier)
          .loadEpisodes(widget.providerId, seasonId);
      if (!mounted) return;
      setState(() {
        _episodes = ref.read(catalogControllerProvider).episodes;
        _selectedSeason = seasonId;
        _loading = false;
      });
    } on AppFailure catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = error;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.series.title),
    content: SizedBox(
      width: 520,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.series.plot != null) Text(widget.series.plot!),
            const SizedBox(height: 12),
            if (_loading) const LinearProgressIndicator(),
            if (_error != null) ...[
              Text(
                _error!.message,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              OutlinedButton.icon(
                onPressed: _loadSeasons,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ] else if (!_loading && _seasons.isEmpty)
              const Text('No seasons were returned by this provider.'),
            if (_seasons.isNotEmpty) ...[
              DropdownButton<String>(
                value: _selectedSeason,
                isExpanded: true,
                items: [
                  for (final season in _seasons)
                    DropdownMenuItem(
                      value: season.id,
                      child: Text(season.name ?? 'Season ${season.number}'),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    _loadEpisodes(value);
                  }
                },
              ),
              if (!_loading && _episodes.isEmpty)
                const Text('No episodes were returned for this season.'),
              for (final episode in _episodes)
                ListTile(
                  dense: true,
                  leading: Text('${episode.number}'),
                  title: Text(episode.title),
                  subtitle: Text(
                    episode.stream == null
                        ? 'Stream unavailable'
                        : 'Stream available',
                  ),
                ),
            ],
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Close'),
      ),
    ],
  );
}
