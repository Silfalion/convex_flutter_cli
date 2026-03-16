# convex_flutter_cli

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Command-line tool for generating type-safe Dart client code from Convex backend schemas, targeting the [`convex_flutter`](https://pub.dev/packages/convex_flutter) package.

This is forked from [`convex_dart_cli`](https://github.com/dickermoshe/convex-dart/tree/main/convex_dart_cli) by [dickermoshe](https://github.com/dickermoshe). Huge thanks to them for the original CLI architecture, type parsing, and code generation logic. This package adapts the code generation templates to target `convex_flutter`'s API instead of `convex_dart`.

## How it works

`convex_flutter_cli` reuses `convex_dart_cli`'s parsing logic (Convex function spec parsing, type mapping, `dart_mappable` schema generation) and generates Dart wrapper functions that call `convex_flutter`'s `ConvexClient` API.

Key differences from `convex_dart_cli`:

- Generated functions call `ConvexClient.instance.query(...)` / `.mutation(...)` / `.action(...)` (positional args, returns JSON string)
- Subscriptions use `ConvexClient.instance.subscribe(...)` wrapped in a `StreamController`
- A `_support.dart` file is generated containing utility types (`Optional`, `TableId`, `Literal`, `Union2-9`, `Uint8ListWithEquality`) so there is no dependency on `convex_dart`
- Uses standard `List<>` instead of `IList<>` (no `fast_immutable_collections` dependency)

## Prerequisites

- [Dart SDK](https://dart.dev/get-dart) >= 3.9.0
- [Node.js](https://nodejs.org/) (required at runtime — the CLI shells out to `npx convex dev` and `npx convex function-spec`)
- A Convex project initialized with `npx convex init` (see [Convex docs](https://docs.convex.dev/quickstarts))
- One of: npm (default), bun, pnpm, or yarn installed

## Installation

Add `convex_flutter_cli` as a dev dependency in your `pubspec.yaml`:

```yaml
dev_dependencies:
  convex_flutter_cli:
    git:
      url: https://github.com/Silfalion/convex_flutter_cli.git
      ref: main
```

Your app should depend on `convex_flutter` as a regular dependency:

```yaml
dependencies:
  convex_flutter: ^3.0.0
```

## Usage

### Development mode (watches for changes)

```bash
dart run convex_flutter_cli generate --js ./path/to/convex/project --output lib/src/convex
```

This starts `convex dev` in the background and regenerates Dart code whenever your Convex functions change. Press `r` to manually trigger regeneration.

### One-shot mode (CI / production)

```bash
dart run convex_flutter_cli generate --js ./path/to/convex/project --output lib/src/convex --prod
```

### Options

| Option | Short | Description | Default |
| --- | --- | --- | --- |
| `--js` | `-j` | Root directory of the JS/Convex project | Current directory |
| `--output` | `-o` | Output directory for generated files | `lib/src/convex` |
| `--js-package-manager` | | Package manager (`npm`, `bun`, `pnpm`, `yarn`) | `npm` |
| `--prod` | | One-shot mode (no dev server) | `false` |
| `--convex-dev-args` | | Extra args for `convex dev` | |
| `--convex-spec-args` | | Extra args for `convex function-spec` | |

## Generated output

Running the CLI generates a directory structure like:

```text
lib/src/convex/
  _support.dart          # Utility types (Optional, TableId, Union, etc.)
  schema.dart            # Table ID types from your Convex schema
  literals.dart          # Literal type definitions
  client.dart            # API record with all functions grouped by module
  functions/
    module_name/
      functionName.dart  # Typed wrapper for each Convex function
```

Each generated function has a typed args record and a typed response, giving you compile-time safety for all your Convex calls.

## Generated code example

Given a Convex query function:

```typescript
// convex/tasks.ts
import { query } from "./_generated/server";
import { v } from "convex/values";

export const list = query({
  args: { limit: v.number() },
  returns: v.array(v.object({ title: v.string(), completed: v.boolean() })),
  handler: async (ctx, args) => {
    return await ctx.db.query("tasks").take(args.limit);
  },
});
```

The CLI generates a typed Dart wrapper:

```dart
// lib/src/convex/functions/tasks/list.dart (generated)
import "package:convex_flutter/convex_flutter.dart";
import "dart:convert";
import "dart:async";
import "../_support.dart";
import "../schema.dart";
import "../literals.dart";

typedef ListArgs = ({double limit});
typedef ListReturns = ({List<({String title, bool completed})> body});

Future<ListReturns> list(ListArgs args) async {
  final serializedArgs = _serialize(args);
  final jsonResponse =
      await ConvexClient.instance.query('tasks:list', serializedArgs);
  final response = jsonDecode(jsonResponse);
  return _deserialize(response);
}

// Reactive stream variant (generated for all queries):
Stream<ListReturns> listStream(ListArgs args) {
  final serializedArgs = _serialize(args);
  late StreamController<ListReturns> controller;
  SubscriptionHandle? handle;
  controller = StreamController<ListReturns>(
    onListen: () async {
      handle = await ConvexClient.instance.subscribe(
        name: 'tasks:list',
        args: serializedArgs,
        onUpdate: (String json) {
          controller.add(_deserialize(jsonDecode(json)));
        },
        onError: (String message, String? data) {
          controller.addError(Exception(message));
        },
      );
    },
    onCancel: () {
      handle?.cancel();
    },
  );
  return controller.stream;
}
```

Use it in your Flutter app:

```dart
import 'package:my_app/src/convex/functions/tasks/list.dart';

// One-shot query
final result = await list((limit: 10));

// Reactive stream
final stream = listStream((limit: 10));
```

## Acknowledgements

This project is built on top of the excellent work done by [dickermoshe](https://github.com/dickermoshe) on [`convex-dart`](https://github.com/dickermoshe/convex-dart). The type parsing, spec processing, and overall CLI architecture are directly reused from `convex_dart_cli`. Thank you for making it open source.

## Contributing

Contributions are welcome! Please [open an issue](https://github.com/Silfalion/convex_flutter_cli/issues) to discuss changes before submitting a PR.

To set up locally:

```bash
git clone https://github.com/Silfalion/convex_flutter_cli.git
cd convex_flutter_cli
dart pub get
```

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
