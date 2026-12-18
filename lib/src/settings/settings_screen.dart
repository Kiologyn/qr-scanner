import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/l10n.dart';
import 'lock_settings.dart';

/// Инструкция по разовой настройке ярлыка (компьютер или Shizuku).
final _setupGuide = Uri.parse(
  'https://github.com/Kiologyn/qr-scanner#lock-screen-shortcut-on-xiaomi',
);

/// Настройки: открытие поверх экрана блокировки и ярлык на нём (Android).
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.api = const LockSettingsApi()});

  final LockSettingsApi api;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  LockSettings? _settings;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_load());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Вернулись из настроек приложения или Shizuku: разрешения могли смениться.
    if (state == AppLifecycleState.resumed) unawaited(_load());
  }

  Future<void> _load() async {
    final settings = await widget.api.load();
    if (mounted) setState(() => _settings = settings);
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } finally {
      _busy = false;
      await _load();
    }
  }

  void _toast(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _setCorner(ShortcutCorner corner) => _run(() async {
    final ok = await widget.api.setCorner(corner);
    if (!ok && mounted) _toast(context.l10n.shortcutChangeFailed);
  });

  Future<void> _grant() => _run(() async {
    final result = await widget.api.grantWithShizuku();
    if (!mounted) return;
    final l = context.l10n;
    switch (result) {
      case GrantResult.ok:
        break;
      case GrantResult.denied:
        _toast(l.grantDenied);
      case GrantResult.notRunning:
        _toast(l.shizukuNotRunning);
      case GrantResult.failed:
        _toast(l.grantFailed);
    }
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = _settings;
    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: s == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                _Section(
                  title: l.settingsLockScreen,
                  children: [
                    SwitchListTile(
                      key: const Key('show-over-lock'),
                      title: Text(l.showOverLock),
                      subtitle: Text(l.showOverLockHint),
                      value: s.showOverLock,
                      onChanged: (value) =>
                          _run(() => widget.api.setShowOverLock(value)),
                    ),
                    // Xiaomi без своего разрешения не пустит на экран
                    // блокировки, даже если переключатель включён.
                    if (s.xiaomi && s.showOverLock && s.lockPermission != true)
                      _Warning(
                        key: const Key('lock-permission-warning'),
                        text: s.lockPermission == false
                            ? l.lockPermissionMissing
                            : l.xiaomiLockPermissionHint,
                        action: l.allow,
                        onPressed: widget.api.openLockPermission,
                      ),
                  ],
                ),
                if (s.shortcutSupported)
                  _Section(
                    title: l.lockShortcut,
                    children: s.canWriteSettings
                        ? _shortcutControls(s)
                        : _shortcutSetup(s),
                  ),
              ],
            ),
    );
  }

  List<Widget> _shortcutControls(LockSettings s) {
    final l = context.l10n;
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: SizedBox(
          width: double.infinity,
          child: SegmentedButton<ShortcutCorner>(
            key: const Key('shortcut-corner'),
            segments: [
              ButtonSegment(
                value: ShortcutCorner.off,
                label: Text(l.lockShortcutOff),
              ),
              ButtonSegment(
                value: ShortcutCorner.left,
                label: Text(l.lockShortcutLeft),
              ),
              ButtonSegment(
                value: ShortcutCorner.right,
                label: Text(l.lockShortcutRight),
              ),
            ],
            selected: {s.corner},
            showSelectedIcon: false,
            onSelectionChanged: _busy
                ? null
                : (selected) => _setCorner(selected.single),
          ),
        ),
      ),
      _Hint(l.lockShortcutHint),
      if (s.corner != ShortcutCorner.off && s.autostart == false)
        _Warning(
          key: const Key('autostart-warning'),
          text: l.autostartMissing,
          action: l.turnOn,
          onPressed: widget.api.openAutostart,
        ),
    ];
  }

  List<Widget> _shortcutSetup(LockSettings s) {
    final l = context.l10n;
    return [
      _Hint(l.lockShortcutSetup),
      if (s.shizuku == ShizukuState.installed) _Hint(l.shizukuNotRunning),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (s.shizuku == ShizukuState.running)
              FilledButton(
                key: const Key('grant-shizuku'),
                onPressed: _busy ? null : _grant,
                child: Text(l.grantWithShizuku),
              ),
            OutlinedButton(
              onPressed: () =>
                  launchUrl(_setupGuide, mode: LaunchMode.externalApplication),
              child: Text(l.howToSetUp),
            ),
          ],
        ),
      ),
    ];
  }
}

/// Заголовок и карточка: так разделы не сливаются в одну ленту строк.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          Card.filled(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [...children, const SizedBox(height: 4)],
            ),
          ),
        ],
      ),
    );
  }
}

/// Пояснение внутри карточки.
class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// Чего не хватает, и кнопка, которая сразу ведёт туда, где это включить.
class _Warning extends StatelessWidget {
  const _Warning({
    super.key,
    required this.text,
    required this.action,
    required this.onPressed,
  });

  final String text;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      padding: const EdgeInsets.fromLTRB(12, 12, 8, 4),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: 20,
                color: colors.onErrorContainer,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  text,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onErrorContainer,
                  ),
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onPressed,
              style: TextButton.styleFrom(
                foregroundColor: colors.onErrorContainer,
              ),
              child: Text(action),
            ),
          ),
        ],
      ),
    );
  }
}
