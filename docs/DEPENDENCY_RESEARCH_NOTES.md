# Dependency Research Notes

## XML

The `xml` package page states that Dart XML provides DOM-based and event-driven parsing, is stable and well tested, supports standard XML/namespaces, and is MIT licensed. The versions page lists `xml` 7.0.1 with minimum Dart SDK 3.11, compatible with this project's Dart 3.13.0. Sources: [1] [2].

## Secure storage

The `flutter_secure_storage` package page describes platform-specific secure key-value storage and lists Android, iOS, macOS, Windows, and Linux support in its package metadata. This is a candidate only; platform behavior and fallback limitations must be verified before completion. Source: [3].

## Persistence

The `drift` package page describes a reactive relational persistence library for Dart/Flutter with Android, iOS, macOS, Windows, Linux, and Web support. `drift_flutter` is described as a Flutter utility for opening Drift databases. `sqlite3` is described as Dart bindings to SQLite for native and Web. These are candidates, not yet adopted; package version, native dependencies, license, migration tooling, and Flutter 3.47 compatibility must be recorded before implementation. Sources: [4] [5] [6].

## References

[1]: https://pub.dev/packages/xml "Dart XML package documentation"
[2]: https://pub.dev/packages/xml/versions "Dart XML version history and minimum SDK"
[3]: https://pub.dev/packages/flutter_secure_storage "Flutter Secure Storage package"
[4]: https://pub.dev/packages/drift "Drift package"
[5]: https://pub.dev/packages/drift_flutter "Drift Flutter package"
[6]: https://pub.dev/packages/sqlite3 "sqlite3 Dart package"
