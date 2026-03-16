import 'package:convex_flutter_cli/src/types.dart';
import 'package:path/path.dart' as path;
import 'package:dart_style/dart_style.dart';
import 'package:cli_tools/cli_tools.dart';

import 'support_types_template.dart';

final _formatter = DartFormatter(
  languageVersion: DartFormatter.latestLanguageVersion,
);

/// Builds all generated files targeting convex_flutter.
///
/// Strategy: let the original convex_dart_cli build schema/literals (which use
/// private types we can't access), then post-process to swap imports.
/// Function files and client.dart are generated from scratch.
Future<void> buildFlutter(
  FunctionsSpec spec,
  ClientBuildContext context, {
  required bool publicSerialize,
  required Logger logger,
}) async {
  // Step 1: Use the original build to get schema + literals (they use private types).
  // We create a temporary context for this.
  final tempContext = ClientBuildContext();
  await spec.build(tempContext, publicSerialize: publicSerialize);

  // Step 2: Grab schema.dart and literals.dart from the original output,
  // swap the convex_dart import for our _support.dart import.
  final schemaCode = tempContext.outputs[path.join("schema.dart")];
  if (schemaCode != null) {
    context.outputs[path.join("schema.dart")] = schemaCode.replaceAll(
      'import "package:convex_dart/src/convex_dart_for_generated_code.dart";',
      'import "_support.dart";',
    );
  }

  final literalsCode = tempContext.outputs[path.join("literals.dart")];
  if (literalsCode != null) {
    context.outputs[path.join("literals.dart")] = literalsCode.replaceAll(
      'import "package:convex_dart/src/convex_dart_for_generated_code.dart";',
      'import "_support.dart";',
    );
  }

  // Step 3: Build function files from scratch (different templates).
  final validFunctionSpecs = <BuiltFunctionSpec>[];

  for (final (index, function)
      in spec.functions.whereType<FunctionSpec>().indexed) {
    try {
      if (function.visibility.kind == VisibilityType.internal) continue;
      final functionContext = FunctionBuildContext(context);
      _buildFlutterFunction(
        function,
        functionContext,
        publicSerialize: publicSerialize,
      );
      final code =
          "${functionContext.headerBuffer}"
          "\n${functionContext.functionBuffer}"
          "\n${functionContext.typedefBuffer}";
      final filePath = path.joinAll(["functions", ...function.pathParts]);
      context.outputs[filePath] = code;
      validFunctionSpecs.add(
        BuiltFunctionSpec(index: index, function: function),
      );
    } catch (e, stackTrace) {
      logger.error(
        "Failed to build function ${function.convexFunctionIdentifier}\n"
        "  Error: $e\n  Stack Trace: $stackTrace\n",
      );
    }
  }

  // Step 4: Build client.dart from scratch (different template).
  final httpFunctions = spec.functions.whereType<HttpFunctionSpec>();
  _buildFlutterClient(context, httpFunctions, logger, validFunctionSpecs, spec.url);

  // Step 5: Generate _support.dart.
  context.outputs[path.join("_support.dart")] = supportTypesTemplate;

  // Step 5.5: Replace IList with List (convex_dart_cli uses fast_immutable_collections,
  // but convex_flutter apps use standard Dart lists).
  for (final entry in context.outputs.entries) {
    context.outputs[entry.key] = entry.value
        .replaceAll('IList<', 'List<')
        .replaceAll('.toIList()', '.toList()');
  }

  // Step 6: Format all outputs.
  int formattedCount = 0;
  int formatFailedCount = 0;
  for (final entry in context.outputs.entries) {
    try {
      context.outputs[entry.key] = _formatter.format(entry.value);
      formattedCount++;
    } catch (e) {
      formatFailedCount++;
      logger.warning("Failed to format ${entry.key}: $e");
    }
  }
  if (formatFailedCount > 0) {
    logger.warning(
      "Formatting: $formattedCount OK, $formatFailedCount failed (still generated).",
    );
  }
}

/// Generates a single function file targeting convex_flutter.
void _buildFlutterFunction(
  FunctionSpec function,
  FunctionBuildContext context, {
  required bool publicSerialize,
}) {
  final serializeMethodName = publicSerialize ? "serialize" : "_serialize";
  final deserializeMethodName =
      publicSerialize ? "deserialize" : "_deserialize";

  final importPathPrefix = List.generate(
    function.pathParts.length,
    (index) => "..",
  ).join("/");

  final argsTypeName = function.argsTypeName;
  final returnsTypeName = function.returnsTypeName;
  final functionName = function.functionName;
  final convexFunctionIdentifier = function.convexFunctionIdentifier;

  // Header — convex_flutter + dart:convert + _support.dart
  context.headerBuffer.write("""
// ignore_for_file: type=lint, unused_import, unnecessary_question_mark, dead_code, dead_null_aware_expression
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter, invalid_use_of_internal_member
import "package:convex_flutter/convex_flutter.dart";
import "dart:convert";
import "dart:async";
import "dart:typed_data";
import "$importPathPrefix/_support.dart";
import "$importPathPrefix/schema.dart";
import "$importPathPrefix/literals.dart";
""");

  // Typedef for args
  switch (function.args) {
    case JsAny():
      break;
    case JsObject obj:
      context.typedefBuffer.write(
        "typedef $argsTypeName = ${obj.dartType(context)};",
      );
    default:
      throw ArgumentError(
        'Function arguments must be JsAny or JsObject. Found: ${function.args.type}',
      );
  }

  // Typedef for returns
  final JsObject returnsObject = switch (function.returns) {
    JsObject obj => obj,
    _ => JsObject({"body": JsField(function.returns, false)}, "object"),
  };
  context.typedefBuffer.write(
    "typedef $returnsTypeName = ${returnsObject.dartType(context)};",
  );

  // Operation type
  final operationType = switch (function.functionType) {
    "Query" => "query",
    "Mutation" => "mutation",
    "Action" => "action",
    _ => throw UnimplementedError(
      "Unsupported function type: ${function.functionType}",
    ),
  };

  final argsParam = argsTypeName != null ? "$argsTypeName args" : "";
  final serializeCall = switch (argsTypeName) {
    String() => "final serializedArgs = $serializeMethodName(args);",
    null => "final serializedArgs = $serializeMethodName(null);",
  };

  // convex_flutter: query() is positional, mutation/action are named
  final clientCall = switch (operationType) {
    "query" =>
      "ConvexClient.instance.query('$convexFunctionIdentifier', serializedArgs)",
    _ =>
      "ConvexClient.instance.$operationType(name: '$convexFunctionIdentifier', args: serializedArgs)",
  };

  context.functionBuffer.writeln('''
Future<$returnsTypeName> $functionName($argsParam) async {
  $serializeCall
  final jsonResponse = await $clientCall;
  final response = jsonDecode(jsonResponse);
  final deserializedResponse = $deserializeMethodName(response);
  return deserializedResponse;
}
''');

  // Stream variant for queries
  if (function.functionType == "Query") {
    context.functionBuffer.writeln("""
Stream<$returnsTypeName> ${functionName}Stream($argsParam) {
  $serializeCall
  late StreamController<$returnsTypeName> controller;
  SubscriptionHandle? handle;
  controller = StreamController<$returnsTypeName>(
    onListen: () async {
      handle = await ConvexClient.instance.subscribe(
        name: '$convexFunctionIdentifier',
        args: serializedArgs,
        onUpdate: (String json) {
          controller.add($deserializeMethodName(jsonDecode(json)));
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
""");
  }

  // Serialize function
  String serializeCode;
  if (function.args is JsAny) {
    serializeCode = "{}";
  } else {
    serializeCode = function.args.serialize(context, "args", nullable: false);
  }

  context.functionBuffer.writeln("""
@pragma("vm:prefer-inline")
Map<String, dynamic> $serializeMethodName(${argsTypeName ?? "void"} args) {
  return $serializeCode;
}

""");

  // Deserialize function
  String deserializeCode = function.returns.deserialize(
    context,
    "map",
    nullable: false,
  );
  if (function.returns is! JsObject) {
    deserializeCode = "(body: $deserializeCode)";
  }

  context.functionBuffer.writeln("""
@pragma("vm:prefer-inline")
$returnsTypeName $deserializeMethodName(dynamic map) {
  return $deserializeCode;
}
""");
}

/// Generates client.dart targeting convex_flutter.
void _buildFlutterClient(
  ClientBuildContext context,
  Iterable<HttpFunctionSpec> httpFunctions,
  Logger logger,
  Iterable<BuiltFunctionSpec> builtFunctionSpecs,
  String url,
) {
  final httpFunctionsBuffer = StringBuffer();
  for (final httpFunction in httpFunctions) {
    try {
      // httpFunction.build() emits `static` (for class context in convex_dart_cli).
      // We need top-level functions, so strip `static `.
      final built = httpFunction.build().replaceFirst('static ', '');
      httpFunctionsBuffer.writeln(built);
    } catch (e, stackTrace) {
      logger.warning(
        "Skipping function ${httpFunction.method.name} ${httpFunction.path}: $e\n"
        "  Stack Trace: $stackTrace\n",
      );
    }
  }

  final tree = TreeNode();
  for (final spec in builtFunctionSpecs) {
    var root = tree;
    for (final part in spec.parts.getRange(0, spec.parts.length - 1)) {
      final node = root.children.putIfAbsent(part, () => TreeNode());
      if (node is! TreeNode) {
        throw StateError(
          "A function cannot have the same name as a folder: '$part'",
        );
      }
      root = node;
    }
    root.children.putIfAbsent(spec.parts.last, () => LeafNode(spec));
  }

  final httpUrl = url.replaceAll(RegExp(r'\.cloud$'), '.site');

  context.outputs[path.join("client.dart")] = """
// ignore_for_file: type=lint, unused_import, unnecessary_question_mark, dead_code
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter, invalid_use_of_internal_member
import 'package:http/http.dart' as \$http;
import 'dart:convert' as \$convert;
${builtFunctionSpecs.map((spec) => "import '${spec.importPath}' as ${spec.prefix} show ${spec.functionNames.join(",")};").join("\n")}

final String httpUrl = "$httpUrl";

$httpFunctionsBuffer

${tree.children.isNotEmpty ? "final api = ${tree.build()};" : ""}
""";
}
