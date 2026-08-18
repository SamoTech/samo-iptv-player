import '../core/failures.dart';
import '../domain/models.dart';
import 'provider_contract.dart';

final class ProviderIdentity {
  const ProviderIdentity(this.value);

  final String value;

  factory ProviderIdentity.create(String value) {
    final normalized = value.trim();
    if (normalized.isEmpty) {
      throw ArgumentError('Provider identity must not be empty.');
    }
    return ProviderIdentity(normalized);
  }

  @override
  bool operator ==(Object other) =>
      other is ProviderIdentity && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

final class ProviderCapabilities {
  ProviderCapabilities(Iterable<ProviderCapability> values)
    : values = Set.unmodifiable(values);

  final Set<ProviderCapability> values;

  bool contains(ProviderCapability capability) => values.contains(capability);

  Set<ProviderCapability> get asSet => values;
}

final class ProviderConfiguration {
  const ProviderConfiguration({
    required this.identity,
    required this.type,
    required this.baseUrl,
    this.transport = const ProviderTransportMetadata(),
  });

  final ProviderIdentity identity;
  final ProviderType type;
  final Uri baseUrl;
  final ProviderTransportMetadata transport;

  Provider get asProvider => Provider(
    id: identity.value,
    name: identity.value,
    type: type,
    baseUrl: baseUrl,
  );
}

final class ProviderTransportMetadata {
  const ProviderTransportMetadata({this.userAgent, this.referer});

  final String? userAgent;
  final String? referer;

  Map<String, String> get safeHeaders => {
    if (userAgent != null && userAgent!.trim().isNotEmpty)
      'User-Agent': userAgent!.trim(),
    if (referer != null && referer!.trim().isNotEmpty)
      'Referer': referer!.trim(),
  };
}

final class ProviderRegistration {
  const ProviderRegistration({
    required this.configuration,
    required this.adapter,
  });

  final ProviderConfiguration configuration;
  final IptvProviderAdapter adapter;
}

abstract interface class ProviderFactory {
  IptvProviderAdapter create(ProviderConfiguration configuration);
}

final class MapProviderFactory implements ProviderFactory {
  final Map<ProviderType, IptvProviderAdapter Function(ProviderConfiguration)>
  _constructors = {};

  void register(
    ProviderType type,
    IptvProviderAdapter Function(ProviderConfiguration) constructor,
  ) {
    _constructors[type] = constructor;
  }

  @override
  IptvProviderAdapter create(ProviderConfiguration configuration) {
    final constructor = _constructors[configuration.type];
    if (constructor == null) {
      throw UnsupportedPlatformFailure(
        'No provider adapter is registered for this provider type.',
      );
    }
    return constructor(configuration);
  }
}

final class InMemoryProviderRegistry implements ProviderRegistry {
  final Map<String, IptvProviderAdapter> _adapters = {};
  final Map<String, int> _generations = {};

  @override
  List<Provider> get providers =>
      List.unmodifiable(_adapters.values.map((adapter) => adapter.provider));

  @override
  void register(IptvProviderAdapter adapter) {
    final id = adapter.provider.id;
    _adapters[id] = adapter;
    _generations[id] = (_generations[id] ?? 0) + 1;
  }

  @override
  IptvProviderAdapter? find(String providerId) => _adapters[providerId];

  @override
  void remove(String providerId) {
    _adapters.remove(providerId);
    _generations[providerId] = (_generations[providerId] ?? 0) + 1;
  }

  int generation(String providerId) => _generations[providerId] ?? 0;

  bool isCurrent(String providerId, int generation) =>
      this.generation(providerId) == generation;

  Future<void> switchTo(String providerId) async {
    for (final entry in _adapters.entries.toList()) {
      if (entry.key != providerId) {
        await entry.value.logout();
        remove(entry.key);
      }
    }
  }
}

final class ProviderResultGuard {
  const ProviderResultGuard(this.registry);

  final InMemoryProviderRegistry registry;

  int capture(String providerId) => registry.generation(providerId);

  T accept<T>(String providerId, int generation, T value) {
    if (!registry.isCurrent(providerId, generation)) {
      throw const ProviderProtocolFailure(
        'The provider changed before the result completed.',
      );
    }
    return value;
  }
}
