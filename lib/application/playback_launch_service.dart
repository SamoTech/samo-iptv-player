import '../core/failures.dart';
import '../domain/models.dart';
import 'provider_application.dart';

/// Application boundary between catalogue/provider actions and playback.
///
/// Providers own protocol-specific resolution. This service accepts only a
/// typed [PlaybackRequest] and returns a [ResolvedPlayback] whose
/// [ResolvedStream] is present before the infrastructure session is created.
final class PlaybackLaunchService {
  const PlaybackLaunchService({required this.providers});

  final ProviderApplicationService providers;

  Future<ResolvedPlayback> resolve(PlaybackRequest request) async {
    final resolved = await providers.resolveProviderStream(request);
    if (resolved.resolvedStream == null) {
      throw const ProviderProtocolFailure(
        'The provider returned no validated media stream.',
      );
    }
    return resolved;
  }

  Future<ResolvedPlayback> resolveArchive({
    required String providerId,
    required String contentId,
    required Stream stream,
    String itemType = 'catchup',
  }) => resolve(
    PlaybackRequest(
      providerId: providerId,
      contentId: contentId,
      stream: stream,
      itemType: itemType,
    ),
  );
}
