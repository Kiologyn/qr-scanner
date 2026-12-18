import 'package:flutter/services.dart';

/// Где на экране блокировки стоит ярлык сканера (MIUI/HyperOS).
enum ShortcutCorner { off, left, right }

/// Установлен ли Shizuku, через который разрешение выдаётся без компьютера.
enum ShizukuState { absent, installed, running }

/// Итог выдачи разрешения через Shizuku.
enum GrantResult { ok, denied, notRunning, failed }

/// Состояние экрана блокировки и ярлыка на нём, как его видит Android.
class LockSettings {
  const LockSettings({
    this.showOverLock = true,
    this.xiaomi = false,
    this.lockPermission,
    this.autostart,
    this.shortcutSupported = false,
    this.canWriteSettings = false,
    this.corner = ShortcutCorner.off,
    this.shizuku = ShizukuState.absent,
  });

  /// Открывать сканер поверх экрана блокировки, не прося её снять.
  final bool showOverLock;

  /// Телефон Xiaomi: показ на экране блокировки требует их разрешения.
  final bool xiaomi;

  /// Разрешение Xiaomi «Экран блокировки»; null — узнать нельзя.
  final bool? lockPermission;

  /// Автозапуск Xiaomi (ярлык после перезагрузки); null — узнать нельзя.
  final bool? autostart;

  /// Есть ярлыки в углах экрана блокировки (MIUI/HyperOS).
  final bool shortcutSupported;

  /// Выдано WRITE_SECURE_SETTINGS: приложение может менять эти ярлыки.
  final bool canWriteSettings;

  final ShortcutCorner corner;
  final ShizukuState shizuku;

  LockSettings copyWith({
    bool? showOverLock,
    bool? canWriteSettings,
    ShortcutCorner? corner,
  }) => LockSettings(
    showOverLock: showOverLock ?? this.showOverLock,
    xiaomi: xiaomi,
    lockPermission: lockPermission,
    autostart: autostart,
    shortcutSupported: shortcutSupported,
    canWriteSettings: canWriteSettings ?? this.canWriteSettings,
    corner: corner ?? this.corner,
    shizuku: shizuku,
  );
}

/// Мост к Android-части (MainActivity, канал qr_scanner/settings).
class LockSettingsApi {
  const LockSettingsApi();

  static const _channel = MethodChannel('qr_scanner/settings');

  Future<LockSettings> load() async {
    final map = await _channel.invokeMapMethod<String, Object?>('get');
    if (map == null) return const LockSettings();
    return LockSettings(
      showOverLock: map['showOverLock'] as bool? ?? true,
      xiaomi: map['xiaomi'] as bool? ?? false,
      lockPermission: map['lockPermission'] as bool?,
      autostart: map['autostart'] as bool?,
      shortcutSupported: map['shortcutSupported'] as bool? ?? false,
      canWriteSettings: map['canWriteSettings'] as bool? ?? false,
      corner: switch (map['shortcutCorner']) {
        'left' => ShortcutCorner.left,
        'right' => ShortcutCorner.right,
        _ => ShortcutCorner.off,
      },
      shizuku: switch (map['shizuku']) {
        'running' => ShizukuState.running,
        'installed' => ShizukuState.installed,
        _ => ShizukuState.absent,
      },
    );
  }

  Future<void> setShowOverLock(bool value) =>
      _channel.invokeMethod('setShowOverLock', value);

  /// true, если ярлык переставлен.
  Future<bool> setCorner(ShortcutCorner corner) async =>
      await _channel.invokeMethod<bool>('setShortcutCorner', switch (corner) {
        ShortcutCorner.left => 'left',
        ShortcutCorner.right => 'right',
        ShortcutCorner.off => 'none',
      }) ??
      false;

  Future<GrantResult> grantWithShizuku() async =>
      switch (await _channel.invokeMethod<String>('grantWithShizuku')) {
        'ok' => GrantResult.ok,
        'denied' => GrantResult.denied,
        'not_running' => GrantResult.notRunning,
        _ => GrantResult.failed,
      };

  /// «Другие разрешения» Xiaomi, где включается «Экран блокировки».
  Future<void> openLockPermission() =>
      _channel.invokeMethod('openLockPermission');

  /// Экран «Автозапуск» Xiaomi со списком приложений.
  Future<void> openAutostart() => _channel.invokeMethod('openAutostart');
}
