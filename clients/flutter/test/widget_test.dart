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

final List<String> windowMethodCalls = [];

void main() {
  const windowChannel = MethodChannel('nez/window');

  setUp(() {
    windowMethodCalls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(windowChannel, (call) async {
          windowMethodCalls.add(call.method);
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(windowChannel, null);
  });

  testWidgets('Nez launches with the floating orb', (tester) async {
    await tester.pumpWidget(const NezApp(chatService: WidgetFakeChatService()));

    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(NezOrb), findsOneWidget);
  });

  testWidgets('clicking the orb opens the companion panel', (tester) async {
    await tester.pumpWidget(const NezApp(chatService: WidgetFakeChatService()));

    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(NezOrb), findsOneWidget);

    await tester.tap(find.byType(NezOrb));
    await tester.pumpAndSettle();

    expect(find.byType(NezOrb), findsNothing);
    expect(find.text('What can I help with?'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('user can send a message and receive a response', (tester) async {
    await tester.pumpWidget(const NezApp(chatService: WidgetFakeChatService()));

    await tester.pump(const Duration(milliseconds: 50));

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

  testWidgets('companion panel wraps long messages at a smaller size', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(368, 538)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const NezApp(chatService: WidgetFakeChatService()));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.byType(NezOrb));
    await tester.pump(const Duration(milliseconds: 500));

    final message = List.filled(
      80,
      'A long message that should wrap.',
    ).join(' ');
    await tester.enterText(find.byType(TextField), message);
    await tester.tap(find.byTooltip('Send message'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text(message), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Collapse to orb'));
    tester.view.physicalSize = const Size(144, 144);
    await tester.pump(const Duration(milliseconds: 80));
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(NezOrb), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('orb dragging and close controls call native window actions', (
    tester,
  ) async {
    await tester.pumpWidget(const NezApp(chatService: WidgetFakeChatService()));
    await tester.pump(const Duration(milliseconds: 50));

    await tester.drag(find.byType(NezOrb), const Offset(24, 8));
    await tester.pump(const Duration(milliseconds: 50));
    expect(windowMethodCalls, contains('startDragging'));

    await tester.tap(find.byTooltip('Close Nez'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(windowMethodCalls, contains('quit'));

    await tester.tap(find.byType(NezOrb));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byTooltip('Quit Nez'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(windowMethodCalls, contains('setMode'));
    expect(windowMethodCalls.where((method) => method == 'quit').length, 2);
  });
}
