import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Разблокировка телефона перед тем, что нельзя делать поверх экрана
/// блокировки: история, фото, открытие ссылок и других приложений.
/// Сканировать, включать фонарик и копировать можно и без неё.
abstract final class DeviceLock {
  static const _channel = MethodChannel('qr_scanner/intents');

  /// true, если телефон разблокирован (уже был или пользователь снял
  /// блокировку сейчас); false, если пользователь отказался.
  static Future<bool> unlock() async {
    if (defaultTargetPlatform != TargetPlatform.android) return true;
    try {
      return await _channel.invokeMethod<bool>('unlock') ?? false;
    } on MissingPluginException {
      // Тесты без Android-части: блокировки нет.
      return true;
    } on PlatformException {
      return false;
    }
  }
}
