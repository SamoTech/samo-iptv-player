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

  bool get liveTv => contains(ProviderCapability.liveTv);
  bool get vod => contains(ProviderCapability.movies);
  bool get series => contains(ProviderCapability.series);
  bool get epg => contains(ProviderCapability.epg);
  bool get catchup => contains(ProviderCapability.catchup);
  bool get timeshift => contains(ProviderCapability.timeshift);
  bool get search => contains(ProviderCapability.search);
  bool get serverInfo => contains(ProviderCapability.serverInfo);
  bool get accountInfo => contains(ProviderCapability.accountInfo);
  bool get expiration => contains(ProviderCapability.expiration);
  bool get multipleConnections =>
      contains(ProviderCapability.multipleConnections);
  bool get archive => contains(ProviderCapability.archive);
  bool get radio => contains(ProviderCapability.radio);
}

final class ProviderConfiguration {
  const ProviderConfiguration({
    required this.identity,
    required this.type,
    required this.baseUrl,
    this.displayName,
    this.isEnabled = true,
    this.transport = const ProviderTransportMetadata(),
  });

  final ProviderIdentity identity;
  final ProviderType type;
  final Uri baseUrl;
  final String? displayName;
  final bool isEnabled;
  final ProviderTransportMetadata transport;

  Provider get asProvider => Provider(
    id: identity.value,
    name: displayName?.trim().isNotEmpty == true
        ? displayName!.trim()
        : identity.value,
    type: type,
    baseUrl: baseUrl,
    isEnabled: isEnabled,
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
  String? _activeProviderId;
  var _activeGeneration = 0;

  @override
  List<Provider> get providers =>
      List.unmodifiable(_adapters.values.map((adapter) => adapter.provider));

  String? get activeProviderId => _activeProviderId;
  int get activeGeneration => _activeGeneration;

  @override
  void register(IptvProviderAdapter adapter) {
    final id = adapter.provider.id;
    if (_adapters.containsKey(id)) {
      throw const ProviderProtocolFailure(
        'A provider with this identity is already registered.',
      );
    }
    _adapters[id] = adapter;
    _generations[id] = (_generations[id] ?? 0) + 1;
  }

  @override
  IptvProviderAdapter? find(String providerId) => _adapters[providerId];

  @override
  void remove(String providerId) {
    _adapters.remove(providerId);
    _generations[providerId] = (_generations[providerId] ?? 0) + 1;
    if (_activeProviderId == providerId) {
      _activeProviderId = null;
      _activeGeneration++;
    }
  }

  void replace(String oldProviderId, IptvProviderAdapter adapter) {
    if (!_adapters.containsKey(oldProviderId)) {
      throw const ProviderProtocolFailure(
        'The provider to replace is missing.',
      );
    }
    final newProviderId = adapter.provider.id;
    if (newProviderId != oldProviderId &&
        _adapters.containsKey(newProviderId)) {
      throw const ProviderProtocolFailure(
        'A provider with this identity is already registered.',
      );
    }
    _adapters.remove(oldProviderId);
    _generations[oldProviderId] = (_generations[oldProviderId] ?? 0) + 1;
    _adapters[newProviderId] = adapter;
    _generations[newProviderId] = (_generations[newProviderId] ?? 0) + 1;
    if (_activeProviderId == oldProviderId) {
      _activeProviderId = newProviderId;
      _activeGeneration++;
    }
  }

  void activate(String providerId) {
    if (!_adapters.containsKey(providerId)) {
      throw const ProviderProtocolFailure(
        'The selected provider is not registered.',
      );
    }
    if (_activeProviderId != providerId) {
      _activeProviderId = providerId;
      _activeGeneration++;
    }
  }

  void deactivate(String providerId) {
    if (_activeProviderId == providerId) {
      _activeProviderId = null;
      _activeGeneration++;
    }
  }

  int generation(String providerId) => _generations[providerId] ?? 0;

  bool isCurrent(String providerId, int generation) =>
      this.generation(providerId) == generation;

  Future<void> switchTo(String providerId) async {
    activate(providerId);
  }
}

final class ProviderRequestGeneration {
  const ProviderRequestGeneration({
    required this.providerId,
    required this.providerGeneration,
    required this.activeProviderId,
    required this.activeGeneration,
  });

  final String providerId;
  final int providerGeneration;
  final String? activeProviderId;
  final int activeGeneration;
}

final class ProviderResultGuard {
  const ProviderResultGuard(this.registry);

  final InMemoryProviderRegistry registry;

  ProviderRequestGeneration capture(String providerId) =>
      ProviderRequestGeneration(
        providerId: providerId,
        providerGeneration: registry.generation(providerId),
        activeProviderId: registry.activeProviderId,
        activeGeneration: registry.activeGeneration,
      );

  T accept<T>(
    String providerId,
    ProviderRequestGeneration generation,
    T value,
  ) {
    if (generation.providerId != providerId ||
        !registry.isCurrent(providerId, generation.providerGeneration) ||
        registry.activeProviderId != providerId ||
        registry.activeGeneration != generation.activeGeneration) {
      throw const ProviderProtocolFailure(
        'The provider changed before the result completed.',
      );
    }
    return value;
  }
}
