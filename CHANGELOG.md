## 0.1.0

- Initial release (forked from [convex_dart_cli](https://github.com/dickermoshe/convex-dart/tree/main/convex_dart_cli) by Moshe Dicker).
- Generates type-safe Dart client code targeting `convex_flutter` instead of `convex_dart`.
- Dev mode: watches for Convex function changes and regenerates code automatically.
- Prod mode: one-shot generation for CI/CD pipelines.
- Generates `_support.dart` with self-contained utility types (no `convex_dart` runtime dependency).
- Subscription support via `StreamController` wrapping `ConvexClient.instance.subscribe()`.
