import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_scanner/l10n/l10n.dart';
import 'package:qr_scanner/src/settings/lock_settings.dart';
import 'package:qr_scanner/src/settings/settings_screen.dart';

/// Android-часть без Android: состояние в полях, вызовы в списке.
class FakeLockSettingsApi extends LockSettingsApi {
  FakeLockSettingsApi(this.state, {this.grantResult = GrantResult.ok});

  LockSettings state;
  final GrantResult grantResult;
  final calls = <String>[];

  @override
  Future<LockSettings> load() async => state;

  @override
  Future<void> setShowOverLock(bool value) async {
    calls.add('showOverLock:$value');
    state = state.copyWith(showOverLock: value);
  }

  @override
  Future<bool> setCorner(ShortcutCorner corner) async {
    calls.add('corner:${corner.name}');
    state = state.copyWith(corner: corner);
    return true;
  }

  @override
  Future<GrantResult> grantWithShizuku() async {
    calls.add('grant');
    if (grantResult == GrantResult.ok) {
      state = state.copyWith(canWriteSettings: true);
    }
    return grantResult;
  }

  @override
  Future<void> openLockPermission() async => calls.add('lockPermission');

  @override
  Future<void> openAutostart() async => calls.add('autostart');
}

Future<void> pumpSettings(WidgetTester tester, LockSettingsApi api) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('ru'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: SettingsScreen(api: api),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('обычный телефон: только открытие поверх блокировки', (
    tester,
  ) async {
    final api = FakeLockSettingsApi(const LockSettings());
    await pumpSettings(tester, api);
    expect(find.text('Открывать поверх экрана блокировки'), findsOneWidget);
    expect(find.text('Ярлык на экране блокировки'), findsNothing);
    expect(find.byKey(const Key('lock-permission-warning')), findsNothing);

    await tester.tap(find.byKey(const Key('show-over-lock')));
    await tester.pumpAndSettle();
    expect(api.calls, ['showOverLock:false']);
    final tile = tester.widget<SwitchListTile>(
      find.byKey(const Key('show-over-lock')),
    );
    expect(tile.value, isFalse);
  });

  testWidgets('HyperOS без разрешения: выдать через Shizuku, затем угол', (
    tester,
  ) async {
    final api = FakeLockSettingsApi(
      const LockSettings(
        xiaomi: true,
        shortcutSupported: true,
        shizuku: ShizukuState.running,
      ),
    );
    await pumpSettings(tester, api);
    expect(find.text('Ярлык на экране блокировки'), findsOneWidget);
    expect(find.text('Как настроить'), findsOneWidget);
    expect(find.byKey(const Key('shortcut-corner')), findsNothing);

    await tester.tap(find.byKey(const Key('grant-shizuku')));
    await tester.pumpAndSettle();
    expect(api.calls, ['grant']);
    expect(find.byKey(const Key('grant-shizuku')), findsNothing);
    expect(find.byKey(const Key('shortcut-corner')), findsOneWidget);
  });

  testWidgets('Shizuku установлен, но не запущен: подсказка без кнопки', (
    tester,
  ) async {
    final api = FakeLockSettingsApi(
      const LockSettings(
        xiaomi: true,
        shortcutSupported: true,
        shizuku: ShizukuState.installed,
      ),
    );
    await pumpSettings(tester, api);
    expect(find.byKey(const Key('grant-shizuku')), findsNothing);
    expect(
      find.text(
        'Shizuku установлен, но не запущен. Запустите его и вернитесь сюда.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('с разрешением: перенос ярлыка вправо', (tester) async {
    final api = FakeLockSettingsApi(
      const LockSettings(
        xiaomi: true,
        lockPermission: true,
        autostart: true,
        shortcutSupported: true,
        canWriteSettings: true,
        corner: ShortcutCorner.left,
      ),
    );
    await pumpSettings(tester, api);
    expect(find.byKey(const Key('autostart-warning')), findsNothing);
    expect(find.byKey(const Key('lock-permission-warning')), findsNothing);
    await tester.tap(find.text('Справа'));
    await tester.pumpAndSettle();
    expect(api.calls, ['corner:right']);
    final segments = tester.widget<SegmentedButton<ShortcutCorner>>(
      find.byKey(const Key('shortcut-corner')),
    );
    expect(segments.selected, {ShortcutCorner.right});
  });

  testWidgets('Xiaomi без «Экрана блокировки»: предупреждение и переход', (
    tester,
  ) async {
    final api = FakeLockSettingsApi(
      const LockSettings(xiaomi: true, lockPermission: false),
    );
    await pumpSettings(tester, api);
    final warning = find.byKey(const Key('lock-permission-warning'));
    expect(warning, findsOneWidget);
    await tester.tap(
      find.descendant(of: warning, matching: find.text('Разрешить')),
    );
    expect(api.calls, ['lockPermission']);

    // Переключатель выключен: разрешение не нужно, предупреждения нет.
    await tester.tap(find.byKey(const Key('show-over-lock')));
    await tester.pumpAndSettle();
    expect(warning, findsNothing);
  });

  testWidgets('ярлык стоит, автозапуск выключен: предупреждение и переход', (
    tester,
  ) async {
    final api = FakeLockSettingsApi(
      const LockSettings(
        xiaomi: true,
        lockPermission: true,
        autostart: false,
        shortcutSupported: true,
        canWriteSettings: true,
        corner: ShortcutCorner.right,
      ),
    );
    await pumpSettings(tester, api);
    final warning = find.byKey(const Key('autostart-warning'));
    expect(warning, findsOneWidget);
    await tester.tap(
      find.descendant(of: warning, matching: find.text('Включить')),
    );
    expect(api.calls, ['autostart']);

    // Ярлык убран: автозапуск не нужен.
    await tester.tap(find.text('Нет'));
    await tester.pumpAndSettle();
    expect(warning, findsNothing);
  });
}
