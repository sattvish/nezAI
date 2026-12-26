import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

typedef BackendProcessStarter = Future<Process> Function(
  String executable,
  List<String> arguments, {
  String? workingDirectory,
});

class BackendProcessManager {
  BackendProcessManager({
    required this.executable,
    required this.workingDirectory,
    this.startupTimeout = const Duration(seconds: 30),
    this.pollInterval = const Duration(milliseconds: 500),
    this.shutdownTimeout = const Duration(seconds: 5),
    BackendProcessStarter? processStarter,
    HttpClient? httpClient,
  }) : _processStarter =
           processStarter ??
           ((executable, arguments, {workingDirectory}) {
             return Process.start(
               executable,
               arguments,
               workingDirectory: workingDirectory,
             );
           }),
       _httpClient = httpClient ?? HttpClient();

  static const MethodChannel _channel = MethodChannel('nez/backend_process');

  final String executable;
  final String workingDirectory;
  final Duration startupTimeout;
  final Duration pollInterval;
  final Duration shutdownTimeout;

  final BackendProcessStarter _processStarter;
  final HttpClient _httpClient;

  Process? _process;
  bool _started = false;
  bool _ownsProcess = false;
  bool _jobCreated = false;
  bool _stopping = false;

  bool get ownsProcess => _ownsProcess;
  bool get isStarted => _started;

  static const List<String> _arguments = [
    '-m',
    'uvicorn',
    'nez_core.api.main:app',
    '--host',
    '127.0.0.1',
    '--port',
    '8765',
  ];

  Future<void> start() async {
    if (_started) return;

    if (await _isBackendHealthy()) {
      _started = true;
      _ownsProcess = false;
      return;
    }

    try {
      await _channel.invokeMethod<void>('createJob');
      _jobCreated = true;

      final process = await _processStarter(
        executable,
        _arguments,
        workingDirectory: workingDirectory,
      );

      _process = process;
      _ownsProcess = true;

      final assigned = await _channel.invokeMethod<bool>(
        'assignProcess',
        process.pid,
      );

      if (assigned != true) {
        throw StateError('Windows did not confirm backend process ownership.');
      }

      process.stdout.transform(const SystemEncoding().decoder).listen((output) {
        stdout.write('[Nez Backend] $output');
      });

      process.stderr.transform(const SystemEncoding().decoder).listen((output) {
        stderr.write('[Nez Backend] $output');
      });

      await _waitUntilHealthy();
      _started = true;
    } catch (_) {
      await stop();
      rethrow;
    }
  }

  Future<void> _waitUntilHealthy() async {
    final stopwatch = Stopwatch()..start();

    while (stopwatch.elapsed < startupTimeout) {
      if (await _isBackendHealthy()) {
        return;
      }

      await Future<void>.delayed(pollInterval);
    }

    throw TimeoutException(
      'Nez backend did not become ready within '
      '${startupTimeout.inSeconds} seconds.',
    );
  }

  Future<bool> _isBackendHealthy() async {
    try {
      final request = await _httpClient
          .getUrl(Uri.parse('http://127.0.0.1:8765/health'))
          .timeout(const Duration(seconds: 2));

      final response = await request.close().timeout(
        const Duration(seconds: 2),
      );

      await response.drain<void>();

      return response.statusCode == HttpStatus.ok;
    } catch (_) {
      return false;
    }
  }

  Future<void> stop() async {
    if (_stopping) return;
    _stopping = true;

    final process = _process;

    _process = null;
    _started = false;

    try {
      if (_ownsProcess && _jobCreated) {
        try {
          await _channel.invokeMethod<void>('closeJob');
          _jobCreated = false;
        } on PlatformException catch (error) {
          stderr.writeln('Could not close backend Job Object: $error');

          process?.kill();
        }

        if (process != null) {
          try {
            await process.exitCode.timeout(shutdownTimeout);
          } on TimeoutException {
            stderr.writeln('Backend did not exit within the shutdown timeout.');
            process.kill();
          }
        }
      } else if (_jobCreated) {
        await _channel.invokeMethod<void>('closeJob');
        _jobCreated = false;
      }
    } finally {
      _ownsProcess = false;
      _jobCreated = false;
      _httpClient.close(force: true);
      _stopping = false;
    }
  }
}
