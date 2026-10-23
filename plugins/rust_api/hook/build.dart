import 'dart:io';

import 'package:code_assets/code_assets.dart';
import 'package:flutter_rust_bridge_hooks/flutter_rust_bridge_hooks.dart';

void main(List<String> args) async {
  await build(args, (input, output) async {
    if (input.userDefines['build_assets'] == false) {
      stdout.writeln('Skipping the Rust build: user-define build_assets=false');
      return;
    }
    await FlutterRustBridgeNativeAssetsBuilder(
      cratePath: 'rust',
      extraCargoEnvironmentVariables: _bindgenEnvironment(input),
    ).run(input: input, output: output);
  });
}

Map<String, String> _bindgenEnvironment(BuildInput input) {
  if (!input.config.buildCodeAssets ||
      input.config.code.targetOS != OS.android) {
    return const {};
  }
  final configured = Platform.environment['LIBCLANG_PATH']?.trim();
  if (configured != null && configured.isNotEmpty) {
    final directory = Directory(configured);
    if (!_containsLibclang(directory)) {
      throw StateError(
        'LIBCLANG_PATH "$configured" holds no libclang library; point it at '
        "the LLVM directory for the NDK's Clang version",
      );
    }
    final environment = {'LIBCLANG_PATH': directory.absolute.path};
    final compiler = input.config.code.cCompiler?.compiler;
    if (compiler != null) {
      final include = _clangIncludeDirectory(compiler).path;
      final existing = Platform.environment['C_INCLUDE_PATH']?.trim();
      environment['C_INCLUDE_PATH'] = existing == null || existing.isEmpty
          ? include
          : '$existing${Platform.isWindows ? ';' : ':'}$include';
    }
    return environment;
  }
  final compiler = input.config.code.cCompiler?.compiler;
  if (compiler == null) {
    return const {};
  }
  final llvmRoot = File.fromUri(compiler).parent.parent;
  for (final name in const ['lib', 'lib64']) {
    final directory = Directory(
      '${llvmRoot.path}${Platform.pathSeparator}$name',
    );
    if (_containsLibclang(directory)) {
      return {'LIBCLANG_PATH': directory.path};
    }
  }
  throw StateError(
    'No libclang under ${llvmRoot.path} (lib or lib64); the NDK Flutter '
    'passed cannot run bindgen for rquickjs',
  );
}

// Standalone libclang cannot locate builtin headers without its InstalledDir.
Directory _clangIncludeDirectory(Uri compiler) {
  final executable = File.fromUri(compiler).path;
  final result = Process.runSync(
    executable,
    const ['--print-resource-dir'],
    runInShell:
        Platform.isWindows &&
        (executable.toLowerCase().endsWith('.cmd') ||
            executable.toLowerCase().endsWith('.bat')),
  );
  if (result.exitCode != 0) {
    throw StateError(
      '`$executable --print-resource-dir` failed with exit code '
      '${result.exitCode}: ${result.stderr.toString().trim()}',
    );
  }
  final resourceDir = result.stdout.toString().trim();
  if (resourceDir.isEmpty) {
    throw StateError('`$executable --print-resource-dir` printed no directory');
  }
  final include = Directory('$resourceDir${Platform.pathSeparator}include');
  if (!include.existsSync()) {
    throw StateError(
      '`$executable --print-resource-dir` returned "$resourceDir", which holds '
      'no include directory for the NDK Clang builtin headers',
    );
  }
  return include;
}

bool _containsLibclang(Directory directory) {
  return directory.existsSync() && directory.listSync().any(_isLibclang);
}

bool _isLibclang(FileSystemEntity entity) {
  return entity.path.split(Platform.pathSeparator).last.startsWith('libclang.');
}
