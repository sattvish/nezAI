import 'package:material_ui/material_ui.dart';

import '../features/chat/data/services/chat_api_service.dart';
import '../features/chat/presentation/screens/nez_shell.dart';

class NezApp extends StatelessWidget {
  const NezApp({super.key, required this.chatService});

  final ChatService chatService;

  static const Color background = Color(0xFF101216);
  static const Color surface = Color(0xFF191D24);
  static const Color elevated = Color(0xFF272D37);
  static const Color aqua = Color(0xFF78D9D0);
  static const Color violet = Color(0xFF8D8AFB);
  static const Color primaryText = Color(0xFFE8EDF2);
  static const Color secondaryText = Color(0xFF9BA5B2);
  static const Color warning = Color(0xFFE9B96E);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nez',
      debugShowCheckedModeBanner: false,
      color: Colors.transparent,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        canvasColor: Colors.transparent,
        colorScheme: const ColorScheme.dark(
          primary: aqua,
          secondary: violet,
          surface: surface,
          error: Color(0xFFFF7777),
        ),
        fontFamily: 'Inter',
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: primaryText),
          bodyMedium: TextStyle(color: primaryText),
          bodySmall: TextStyle(color: secondaryText),
          titleLarge: TextStyle(
            color: primaryText,
            fontWeight: FontWeight.w600,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: elevated,
          hintStyle: const TextStyle(color: secondaryText),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF343B47)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: aqua, width: 1.3),
          ),
        ),
      ),
      home: NezShell(chatService: chatService),
    );
  }
}
