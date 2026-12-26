import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:nez_desktop/app/nez_app.dart';
import 'package:nez_desktop/features/chat/data/models/chat_response.dart';
import 'package:nez_desktop/features/chat/data/services/chat_api_service.dart';
import 'package:nez_desktop/features/chat/presentation/widgets/nez_orb.dart';

class WidgetFakeChatService implements ChatService {
  const WidgetFakeChatService();

  @override
  Future<bool> checkConnection() async => true;

  @override
  Future<ChatResponse> sendMessage(String message) async {
    return const ChatResponse(
      requestId: 'widget-test',
      content: 'Nez widget test response',
      success: true,
    );
  }
}

void main() {
  const windowChannel = MethodChannel('nez/window');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(windowChannel, (call) async {
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(windowChannel, null);
  });

  testWidgets('Nez launches with the floating orb', (tester) async {
    await tester.pumpWidget(const NezApp(chatService: WidgetFakeChatService()));

    await tester.pumpAndSettle();

    expect(find.byType(NezOrb), findsOneWidget);
  });

  testWidgets('clicking the orb opens the companion panel', (tester) async {
    await tester.pumpWidget(const NezApp(chatService: WidgetFakeChatService()));

    await tester.pumpAndSettle();

    expect(find.byType(NezOrb), findsOneWidget);

    await tester.tap(find.byType(NezOrb));
    await tester.pumpAndSettle();

    expect(find.byType(NezOrb), findsNothing);
    expect(find.text('What can I help with?'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('user can send a message and receive a response', (tester) async {
    await tester.pumpWidget(const NezApp(chatService: WidgetFakeChatService()));

    await tester.pumpAndSettle();

    // Expand the orb into the companion panel.
    await tester.tap(find.byType(NezOrb));
    await tester.pumpAndSettle();

    // Enter and send a message.
    await tester.enterText(find.byType(TextField), 'Hello Nez');
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();

    expect(find.text('Hello Nez'), findsOneWidget);
    expect(find.text('Nez widget test response'), findsOneWidget);
  });
}
