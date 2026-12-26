import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'app/nez_app.dart';
import 'core/config/api_config.dart';
import 'core/network/nez_api_client.dart';
import 'core/process/backend_process_manager.dart';
import 'features/chat/data/services/chat_api_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final backendManager = BackendProcessManager(
    executable: ApiConfig.resolvedBackendExecutable,
    workingDirectory: ApiConfig.resolvedBackendWorkingDirectory,
  );

  try {
    await backendManager.start();

    final apiClient = NezApiClient(
      baseUrl: ApiConfig.baseUrl,
      timeout: ApiConfig.requestTimeout,
    );

    final chatService = ChatApiService(apiClient);

    runApp(
      _NezRuntime(
        backendManager: backendManager,
        apiClient: apiClient,
        chatService: chatService,
      ),
    );
  } catch (error, stackTrace) {
    stderr.writeln('Nez startup failed: $error');
    stderr.writeln(stackTrace);

    await backendManager.stop();

    runApp(_StartupErrorApp(error: error.toString()));
  }
}

class _NezRuntime extends StatefulWidget {
  const _NezRuntime({
    required this.backendManager,
    required this.apiClient,
    required this.chatService,
  });

  final BackendProcessManager backendManager;
  final NezApiClient apiClient;
  final ChatService chatService;

  @override
  State<_NezRuntime> createState() => _NezRuntimeState();
}

class _NezRuntimeState extends State<_NezRuntime> {
  @override
  void dispose() {
    widget.apiClient.close();
    unawaited(widget.backendManager.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NezApp(chatService: widget.chatService);
  }
}

class _StartupErrorApp extends StatelessWidget {
  const _StartupErrorApp({required this.error});

  final String error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nez Startup Error',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF101216),
      ),
      home: Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: Color(0xFFFF7777),
                    size: 48,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Nez could not start',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFE8EDF2),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'The local Python backend failed to start. '
                    'Check the backend configuration and try again.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF9BA5B2)),
                  ),
                  const SizedBox(height: 20),
                  SelectableText(
                    error,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFE9B96E),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
