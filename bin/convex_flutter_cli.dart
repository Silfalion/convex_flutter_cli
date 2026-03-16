import 'dart:async';
import 'dart:io';
import 'package:config/config.dart';
import 'dart:convert';
import 'package:path/path.dart' as path;
import 'package:convex_flutter_cli/src/types.dart';
import 'package:convex_flutter_cli/src/flutter_generator.dart';
import 'package:cli_tools/cli_tools.dart';
import 'package:locked_async/locked_async.dart';

Future<int> main(List<String> args) async {
  final commandRunner = BetterCommandRunner(
    'convex_flutter_cli',
    'CLI for generating type-safe Dart Convex Client targeting convex_flutter',
    globalOptions: [StandardGlobalOption.quiet, StandardGlobalOption.verbose],
  );
  commandRunner.addCommand(GenerateCommand(commandRunner));

  await commandRunner.run(args);
  return 0;
}

class GenerateCommand extends BetterCommand<CliOptions, void> {
  GenerateCommand(this.commandRunner) : super(options: CliOptions.values);
  final BetterCommandRunner commandRunner;

  @override
  String get name => 'generate';

  @override
  String get description =>
      'Generate the Dart Convex Client targeting convex_flutter';

  Logger? _logger;
  Logger get logger {
    if (_logger != null) {
      return _logger!;
    }
    final LogLevel logLevel;
    if (commandRunner.globalConfiguration.value(StandardGlobalOption.verbose)) {
      logLevel = LogLevel.debug;
    } else if (commandRunner.globalConfiguration.value(
      StandardGlobalOption.quiet,
    )) {
      logLevel = LogLevel.error;
    } else {
      logLevel = LogLevel.info;
    }
    _logger = StdOutLogger(logLevel);
    return _logger!;
  }

  final LockedAsync _lockedTask = LockedAsync();

  (String, List<String>) _buildConvexDevCommand(
    Configuration<CliOptions> config,
  ) {
    var convexDevArgs = config.optionalValue(CliOptions.convexDevArgs);
    final prod = config.value(CliOptions.prod);
    if (prod && convexDevArgs?.contains("--prod") != true) {
      convexDevArgs = "$convexDevArgs --prod";
    }
    final jsPackageManager = config.value(CliOptions.jsPackageManager);
    return (
      jsPackageManager.executableRunCommand,
      ["convex", "dev", ?convexDevArgs],
    );
  }

  (String, List<String>) _buildConvexSpecCommand(
    Configuration<CliOptions> config,
  ) {
    var convexSpecArgs = config.optionalValue(CliOptions.convexSpecArgs);
    final jsPackageManager = config.value(CliOptions.jsPackageManager);
    return (
      jsPackageManager.executableRunCommand,
      ["convex", "function-spec", ?convexSpecArgs],
    );
  }

  void buildFlutterClient(Configuration<CliOptions> config) {
    final (command, args) = _buildConvexSpecCommand(config);
    final workingDirectory = config.value(CliOptions.jsRoot);
    final outputDir = config.value(CliOptions.outputDir);
    final publicSerialize = config.value(CliOptions.publicSerialize);
    _lockedTask.run((state) async {
      logger.info("Generating Flutter client...", type: TextLogType.init);
      logger.debug(
        'Running command: $command ${args.join(" ")} in directory: ${workingDirectory.path}',
      );
      // Run convex function-spec and capture stdout directly (no shell interpolation)
      final result = await state.wait(
        () => Process.run(
          command,
          args,
          workingDirectory: workingDirectory.path,
        ),
      );

      if (result.exitCode != 0) {
        logger.error(
          "Failed to generate Flutter client - convex function-spec command failed",
        );
        logger.error(
          "Command Details:\n"
          "  Command: $command ${args.join(" ")}\n"
          "  Working Directory: ${workingDirectory.path}\n"
          "  Exit Code: ${result.exitCode}\n"
          "  Stderr: ${result.stderr.toString().trim()}",
        );
        return;
      }
      final stdout = result.stdout.toString();
      logger.debug('Read ${stdout.length} characters from function spec');
      final FunctionsSpec spec;
      try {
        spec = FunctionsSpecMapper.fromJson(stdout);
      } catch (e, stackTrace) {
        logger.error("Failed to parse convex function-spec JSON output");
        logger.error(
          "Parse Error Details:\n"
          "  Error: $e\n"
          "  Raw Output Length: ${stdout.toString().length} characters\n"
          "  Output Preview: ${stdout.toString().length > 200 ? '${stdout.toString().substring(0, 200)}...' : stdout.toString()}",
        );
        logger.debug("Stack trace: $stackTrace");
        logger.debug(stdout.toString());
        return;
      }
      logger.debug(
        'Generating client from spec to directory: ${outputDir.path}',
      );

      // Use the flutter generator instead of the convex_dart generator
      final context = ClientBuildContext();
      await buildFlutter(spec, context, publicSerialize: publicSerialize, logger: logger);

      logger.info("Cleaning output directory: ${outputDir.path}");
      await state.wait(() => _wipeDartFiles(outputDir));

      final tasks = <String, String>{};
      for (final entry in context.outputs.entries) {
        final filePath = path.join(outputDir.path, entry.key);
        tasks[filePath] = entry.value;
      }

      logger.info('Generating ${tasks.length} Dart files...');

      final createTasks = <Future<void>>[];
      for (final entry in tasks.entries) {
        final file = File(entry.key);
        createTasks.add(file.create(recursive: true));
      }
      await state.wait(() => Future.wait(createTasks));

      final writeTasks = <Future<void>>[];
      for (final entry in tasks.entries) {
        final file = File(entry.key);
        writeTasks.add(file.writeAsString(entry.value));
      }
      await state.wait(() => Future.wait(writeTasks));
      logger.info(
        'Successfully wrote ${tasks.length} files',
        type: TextLogType.success,
      );
      logger.info(
        "Flutter client generated successfully!",
        type: TextLogType.success,
      );
    });
  }

  Future<void> _wipeDartFiles(Directory dir) async {
    if (!await dir.exists()) return;
    await for (final file in dir.list(recursive: true)) {
      if (file is File && file.path.endsWith(".dart")) {
        await file.delete();
      }
    }
    _removeEmptyDirectories(dir);
  }

  void _removeEmptyDirectories(Directory directory) {
    for (final entity in directory.listSync()) {
      if (entity is Directory) {
        _removeEmptyDirectories(entity);
      }
    }
    if (directory.listSync().isEmpty) {
      try {
        directory.deleteSync();
      } catch (_) {}
    }
  }

  @override
  Future<void> runWithConfig(Configuration<CliOptions> config) async {
    // Listen for 'r' key to manually trigger generation
    try {
      stdin.echoMode = false;
      stdin.lineMode = false;
      stdin.listen((List<int> data) {
        String input = String.fromCharCodes(data).toLowerCase();
        if (input == 'r') {
          buildFlutterClient(config);
        }
      });
    } on StdinException {
      // Non-interactive terminal — skip stdin listener
    }
    if (config.value(CliOptions.prod) || !stdin.hasTerminal) {
      logger.info("Generating Flutter client (one-shot mode)...");
      buildFlutterClient(config);
      return;
    }

    final workingDirectory = config.value(CliOptions.jsRoot);
    final (command, args) = _buildConvexDevCommand(config);

    logger.info(
      "Starting Convex development server...",
      type: TextLogType.init,
    );

    final Process devProcess;
    try {
      devProcess = await Process.start(
        command,
        args,
        runInShell: true,
        workingDirectory: workingDirectory.path,
      );
      logger.info(
        "Convex dev process started (PID: ${devProcess.pid})",
        type: TextLogType.success,
      );
    } catch (e) {
      logger.error("Failed to start convex dev process: $e");
      return;
    }

    devProcess.stdout.transform(utf8.decoder).transform(LineSplitter()).listen((
      event,
    ) {
      logger.info("convex dev stdout: $event");
      if (event.contains("Convex functions ready")) {
        buildFlutterClient(config);
      }
    });
    devProcess.stderr.transform(utf8.decoder).transform(LineSplitter()).listen((
      event,
    ) {
      logger.info("convex dev stderr: $event");
      if (event.contains("Convex functions ready")) {
        buildFlutterClient(config);
      }
    });

    await devProcess.exitCode;
    logger.info("Convex dev process exited, exiting...");
  }
}

Directory _defaultJsRoot() => Directory.current;
Directory _defaultOutputDir() => Directory("lib/src/convex");

enum JsPackageManager {
  npm('npx'),
  bun('bunx'),
  pnpm('pnpx'),
  yarn('yarn dlx');

  const JsPackageManager(this.executableRunCommand);
  final String executableRunCommand;
}

enum CliOptions<V> implements OptionDefinition<V> {
  jsRoot(
    DirOption(
      argName: 'js',
      argAbbrev: 'j',
      fromDefault: _defaultJsRoot,
      helpText: 'The root directory of the JS project',
      mode: PathExistMode.mustExist,
    ),
  ),
  outputDir(
    DirOption(
      argName: 'output',
      argAbbrev: 'o',
      fromDefault: _defaultOutputDir,
      helpText:
          'The directory to output the generated files to. Defaults to lib/src/convex in the Dart project.',
      mode: PathExistMode.mayExist,
    ),
  ),
  jsPackageManager(
    EnumOption(
      enumParser: EnumParser(JsPackageManager.values),
      argName: 'js-package-manager',
      helpText:
          'The package manager of the JS project. Defaults to npm if not specified.',
      defaultsTo: JsPackageManager.npm,
      allowedValues: JsPackageManager.values,
    ),
  ),
  convexDevArgs(
    StringOption(
      argName: 'convex-dev-args',
      helpText: 'Additional arguments to pass to the convex dev command.',
      mandatory: false,
    ),
  ),
  convexSpecArgs(
    StringOption(
      argName: 'convex-spec-args',
      helpText: 'Additional arguments to pass to the convex spec command.',
      mandatory: false,
    ),
  ),
  publicSerialize(
    FlagOption(
      argName: 'public-serialize',
      helpText: 'Whether to generate public deserialize/serialize functions.',
      defaultsTo: false,
      hide: true,
    ),
  ),
  prod(
    FlagOption(
      argName: 'prod',
      helpText:
          'Whether to run in one-shot mode (no dev server). Defaults to false.',
      defaultsTo: false,
    ),
  );

  const CliOptions(this.option);

  @override
  final ConfigOptionBase<V> option;
}
