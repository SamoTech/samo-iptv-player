# Dependency Evidence

## Direct dependencies

| Package | Version | Purpose | Evidence | License/status |
|---|---:|---|---|---|
| `flutter_riverpod` | `3.4.2` | Selected state/dependency management | Existing architecture decision; resolved by Flutter 3.47.0/Dart 3.13.0 | Resolved in `pubspec.lock`; full supply-chain review remains part of security/CI work |
| `xml` | `7.0.1` | XMLTV parsing | Pub.dev documentation states DOM and event-driven parsing, stable/testing status, MIT license, and minimum Dart 3.11; project uses Dart 3.13.0 [1] | Compatible with current Dart floor; bounded input limits remain enforced by application code |

## XML package decision

The `xml` package was selected instead of writing a custom XML parser because the verified package documentation provides standard XML parsing, event-driven APIs for large documents, namespace support, and a documented MIT license [1]. The current XMLTV adapter uses bounded DOM parsing with an explicit character and entry cap. It accepts only explicit local `file:` sources at the source boundary. Remote scheduling, tokenized URLs, archive playback, and catch-up are not introduced.

## Dependency discipline

No media engine, database, secure-storage, or networking dependency has been added in this milestone. Those packages require separate platform, native-dependency, maintenance, licensing, and security evaluation before adoption. `pubspec.lock` is committed for reproducibility. The analyzer currently reports no issues and the full test suite passes 23 tests after this milestone's provider/protocol additions.

## References

[1]: https://pub.dev/packages/xml "Dart XML package documentation, supported APIs, version compatibility, and MIT license"
[2]: https://pub.dev/packages/xml/versions "Dart XML package version history and minimum Dart SDK requirements"
[3]: https://riverpod.dev "Riverpod documentation"
