import 'package:flutter/material.dart';
import '../services/celestium_chest.dart';
import '../l10n/app_localizations.dart';

class LockGate extends StatefulWidget {
  final Widget child;

  const LockGate({super.key, required this.child});

  @override
  State<LockGate> createState() => _LockGateState();
}

class _LockGateState extends State<LockGate> {
  final _pinCtrl = TextEditingController();
  String? _savedPin;
  bool _loading = true;
  bool _wrongPin = false;

  @override
  void initState() {
    super.initState();
    _loadPin();
  }

  Future<void> _loadPin() async {
    final chest = CelestiumChest();
    _savedPin = await chest.loadPin();
    setState(() => _loading = false);
  }

  Future<void> _checkPin() async {
    if (_pinCtrl.text.trim() == _savedPin) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => widget.child),
      );
    } else {
      setState(() => _wrongPin = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Якщо PIN ще не встановлений → пропускаємо екран
    if (_savedPin == null) {
      return widget.child;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(t.pinTitle),
        centerTitle: true,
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
              decoration: InputDecoration(
                labelText: t.pinLabel,
                errorText: _wrongPin ? t.wrongPin : null,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _checkPin,
              child: Text(t.pinButton),
            )
          ],
        ),
      ),
    );
  }
}
