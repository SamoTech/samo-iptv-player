# Dependency Evidence

## Direct dependencies

| Package | Resolved version | Purpose | Platform/compatibility evidence | License/status |
|---|---:|---|---|---|
| `flutter_riverpod` | 3.4.2 | State/dependency management | Existing architecture decision; analyzer and Riverpod controller tests pass with Flutter 3.47.0/Dart 3.13.0 | Resolved in `pubspec.lock`; supply-chain review remains part of the security workflow |
| `http` | 1.6.0 | Cross-platform HTTP transport for M3U/Xtream setup and provider requests | Resolved by `flutter pub add http`; used behind infrastructure transport interfaces so widgets remain protocol-agnostic [1] | Adopted; request limits/error mapping and security review remain active |
| `xml` | 7.0.1 | XMLTV parsing | Pub.dev documentation states DOM/event-driven parsing, namespace support, stable/testing status, MIT license, and Dart 3.11 minimum; project uses Dart 3.13.0 [2] | Adopted with bounded parser limits |
| `drift` | 2.34.3 | Typed relational persistence over SQLite | Pub.dev describes typed queries, transactions, migrations, indexes, Android/iOS/macOS/Windows/Linux/Web support, and production use [3] | Adopted; real in-memory database tests pass |
| `drift_flutter` | 0.3.1 | Flutter database opening | Native platforms use application documents storage; Web requires `sqlite3.wasm` and `drift_worker.js` assets before Web persistence can be claimed [4] | Adopted; native/Web artifact validation remains pending |
| `flutter_secure_storage` | 11.0.0 | Platform secure key-value storage | Pub.dev documents Android/iOS/macOS/Windows/Linux support, experimental WebCrypto, HTTPS/localhost Web requirement, Android API 23 floor, Linux libsecret, Windows C++ ATL, and Apple Keychain Sharing prerequisites [5] | Adopted behind explicit adapter; native platform canaries remain pending |
| `drift_dev` | 2.34.5 | Drift schema code generation | Resolved by build_runner; generated database source committed | Development-only |
| `build_runner` | 2.16.0 | Dart code generation | Used to generate `drift_database.g.dart` | Development-only |

## Production persistence decision

Drift is now the selected production database backend behind `PersistenceStore`. The schema includes providers, favorites, history, and settings with provider/item/time indexes, versioned migration hooks, transactional copy-on-write application state, and explicit secret exclusion. `test/drift_database_test.dart` verifies real SQLite-backed in-memory migration, persistence, reload mapping, and rollback behavior. This is not a claim that every native/Web target has been built or packaged; those gates remain platform-runner work.

## Secure-storage decision

`flutter_secure_storage` is now the selected production secret backend behind `SecureKeyValueStore`, `SecureCredentialStore`, and `SecureSessionStore`. Credentials are split into provider-scoped keys, sessions are stored separately, deletion and clear operations exist, and the Web strategy remains explicitly limited because WebCrypto/local storage does not provide equivalent OS-keychain semantics. `test/secure_storage_test.dart` uses an injected in-memory key-value implementation to verify adapter behavior without invoking platform channels; platform canaries must still run on correct runners.

## Dependency discipline

No media engine was adopted in this milestone. The playback backend remains an evidence-based high-risk decision. All resolved versions are locked in `pubspec.lock`. Package upgrades must update this document, the decision record, security review, and evidence manifest.

## References

[1]: https://pub.dev/packages/http "Dart HTTP client package"
[2]: https://pub.dev/packages/xml "Dart XML package documentation, supported APIs, version compatibility, and MIT license"
[3]: https://pub.dev/packages/drift "Drift package documentation, typed persistence, migrations, indexes, and platforms"
[4]: https://pub.dev/packages/drift_flutter "drift_flutter database opening and Web asset requirements"
[5]: https://pub.dev/packages/flutter_secure_storage "flutter_secure_storage platform behavior, Web limitations, and native prerequisites"
[6]: https://pub.dev/packages/drift_dev "Drift code generation package"
[7]: https://pub.dev/packages/build_runner "Dart build_runner package"
