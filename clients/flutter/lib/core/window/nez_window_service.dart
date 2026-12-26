import 'package:flutter/services.dart';

class NezWindowService {
  NezWindowService._();

  static const MethodChannel _channel = MethodChannel('nez/window');

  static Future<void> setMode(String mode) async {
    await _channel.invokeMethod<void>('setMode', mode);
  }

  static Future<void> startDragging() async {
    await _channel.invokeMethod<void>('startDragging');
  }

  static Future<void> quit() async {
    await _channel.invokeMethod<void>('quit');
  }
}
