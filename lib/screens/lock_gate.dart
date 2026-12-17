import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../services/biometric_service.dart';
import '../services/celestium_chest.dart';
import '../l10n/app_localizations.dart';

/// Обгортка над усім навігатором застосунку (через `MaterialApp.builder`).
///
/// * При старті показує екран PIN, якщо PIN встановлено.
/// * Блокує знову, якщо застосунок був у фоні довше за [relockAfter].
/// * На iOS ховає вміст у перемикачі застосунків.
///
/// Вміст під замком лишається змонтованим (Offstage), тож незбережений
/// текст у редакторі не губиться.
class LockGate extends StatefulWidget {
  final Widget child;

  /// Невеликий запас, щоб вибір файлу бекапу (застосунок іде у фон) не блокував.
  static const relockAfter = Duration(minutes: 1);

  const LockGate({super.key, required this.child});

  @override
  State<LockGate> createState() => _LockGateState();
}

class _LockGateState extends State<LockGate> {
  final _chest = CelestiumChest();
  late final AppLifecycleListener _lifecycle;

  bool _loading = true;
  bool _locked = false;
  bool _obscured = false;
  DateTime? _hiddenAt;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _hiddenAt = DateTime.now(),
      onShow: _onShow,
      onInactive: () {
        if (defaultTargetPlatform == TargetPlatform.iOS && mounted) {
          setState(() => _obscured = true);
        }
      },
      onResume: () {
        if (_obscured && mounted) setState(() => _obscured = false);
      },
    );
    _init();
  }

  Future<void> _init() async {
    final hasPin = await _chest.hasPin();
    if (!mounted) return;
    setState(() {
      _locked = hasPin;
      _loading = false;
    });
  }

  Future<void> _onShow() async {
    final hiddenAt = _hiddenAt;
    _hiddenAt = null;
    if (hiddenAt == null || _locked) return;
    if (DateTime.now().difference(hiddenAt) < LockGate.relockAfter) return;

    final hasPin = await _chest.hasPin();
    if (hasPin && mounted) setState(() => _locked = true);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Offstage(offstage: _loading || _locked, child: widget.child),
        if (_loading)
          const _Cover(spinner: true)
        else if (_locked)
          Positioned.fill(
            // Окремий навігатор дає Overlay для TextField на екрані PIN
            child: HeroControllerScope.none(
              child: Navigator(
                onGenerateRoute: (_) => MaterialPageRoute(
                  builder: (_) => _LockPage(
                    chest: _chest,
                    onUnlocked: () => setState(() => _locked = false),
                  ),
                ),
              ),
            ),
          ),
        if (_obscured && !_locked && !_loading) const _Cover(),
      ],
    );
  }
}

class _Cover extends StatelessWidget {
  final bool spinner;
  const _Cover({this.spinner = false});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ColoredBox(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: spinner ? const Center(child: CircularProgressIndicator()) : null,
      ),
    );
  }
}

class _LockPage extends StatefulWidget {
  final CelestiumChest chest;
  final VoidCallback onUnlocked;

  const _LockPage({required this.chest, required this.onUnlocked});

  @override
  State<_LockPage> createState() => _LockPageState();
}

class _LockPageState extends State<_LockPage> {
  final _pinCtrl = TextEditingController();
  bool _wrongPin = false;
  bool _busy = false;
  int _lockSeconds = 0;
  Timer? _ticker;
  bool _bioEnabled = false;
  bool _bioBusy = false;

  @override
  void initState() {
    super.initState();
    widget.chest.pinLockRemaining().then(_startCountdown);
    _initBiometric();
  }

  Future<void> _initBiometric() async {
    final enabled = await widget.chest.isBiometricEnabled() &&
        await BiometricService.isAvailable();
    if (!mounted || !enabled) return;
    setState(() => _bioEnabled = true);
    // Одразу пропонуємо відбиток — PIN лишається запасним варіантом
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryBiometric());
  }

  Future<void> _tryBiometric() async {
    if (_bioBusy || !mounted) return;
    setState(() => _bioBusy = true);
    final ok = await BiometricService.authenticate(
      AppLocalizations.of(context)!.biometricReason,
    );
    if (!mounted) return;
    setState(() => _bioBusy = false);
    if (ok) {
      await widget.chest.markUnlocked();
      widget.onUnlocked();
    }
  }

  void _startCountdown(Duration d) {
    _ticker?.cancel();
    if (!mounted || d <= Duration.zero) return;
    setState(() => _lockSeconds = (d.inMilliseconds / 1000).ceil());
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _lockSeconds--);
      if (_lockSeconds <= 0) t.cancel();
    });
  }

  Future<void> _checkPin() async {
    if (_busy || _lockSeconds > 0) return;
    setState(() => _busy = true);

    final result = await widget.chest.checkPin(_pinCtrl.text.trim());
    if (!mounted) return;

    if (result.ok) {
      widget.onUnlocked();
      return;
    }

    _pinCtrl.clear();
    setState(() {
      _busy = false;
      _wrongPin = true;
    });
    if (result.isLocked) _startCountdown(result.lockedFor);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _pinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locked = _lockSeconds > 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.pinTitle),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            TextField(
              controller: _pinCtrl,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
              autofocus: true,
              enabled: !locked,
              onSubmitted: (_) => _checkPin(),
              decoration: InputDecoration(
                labelText: t.pinLabel,
                errorText: locked
                    ? t.pinLocked(_lockSeconds)
                    : (_wrongPin ? t.wrongPin : null),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: (_busy || locked) ? null : _checkPin,
              child: Text(t.pinButton),
            ),
            if (_bioEnabled) ...[
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: _bioBusy ? null : _tryBiometric,
                icon: const Icon(Icons.fingerprint, size: 28),
                label: Text(t.useBiometrics),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
