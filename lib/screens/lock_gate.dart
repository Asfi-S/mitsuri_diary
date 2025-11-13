// lib/screens/lock_gate.dart

import 'package:flutter/material.dart';
import '../services/celestium_chest.dart';

class LockGate extends StatefulWidget {
  final Widget child;
  const LockGate({super.key, required this.child});

  @override
  State<LockGate> createState() => _LockGateState();
}

class _LockGateState extends State<LockGate> {
  final _pinCtrl = TextEditingController();
  final _chest = CelestiumChest();
  String? _savedPin;

  @override
  void initState() {
    super.initState();
    _loadPin();
  }

  Future<void> _loadPin() async {
    final p = await _chest.loadPin();
    setState(() => _savedPin = p);
  }

  Future<void> _tryUnlock() async {
    if (_pinCtrl.text == _savedPin) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => widget.child),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Невірний PIN")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_savedPin == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Введи PIN")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _pinCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: "PIN"),
              onSubmitted: (_) => _tryUnlock(),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _tryUnlock,
              child: const Text("Розблокувати"),
            ),
          ],
        ),
      ),
    );
  }
}
