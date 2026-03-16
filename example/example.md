# convex_flutter_cli example

## Setup

1. Have a Convex project with functions defined in `convex/`.

2. Add `convex_flutter_cli` as a dev dependency and `convex_flutter` as a regular dependency in your Flutter project's `pubspec.yaml`.

3. Run in development mode (watches for changes):

```bash
dart run convex_flutter_cli generate --js ../my-convex-project --output lib/src/convex
```

4. Or run once for CI:

```bash
dart run convex_flutter_cli generate --js ../my-convex-project --output lib/src/convex --prod
```

## Using generated code

```dart
import 'package:my_app/src/convex/functions/tasks/list.dart';

// One-shot query
final result = await list((limit: 10));

// Reactive stream (generated for all query functions)
final stream = listStream((limit: 10));
```
