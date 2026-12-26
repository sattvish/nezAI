import 'dart:io';

class ApiConfig {
  ApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'NEZ_API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8765',
  );

  static const Duration requestTimeout = Duration(seconds: 130);

  // Development defaults. Paths are relative to the Flutter project
  // working directory: clients/flutter.
  static const String backendExecutable = String.fromEnvironment(
    'NEZ_BACKEND_EXECUTABLE',
    defaultValue: r'..\..\.venv\Scripts\python.exe',
  );

  static const String backendWorkingDirectory = String.fromEnvironment(
    'NEZ_BACKEND_WORKING_DIRECTORY',
    defaultValue: r'..\..',
  );

  static String get resolvedBackendExecutable {
    return File(backendExecutable).absolute.path;
  }

  static String get resolvedBackendWorkingDirectory {
    return Directory(backendWorkingDirectory).absolute.path;
  }
}
