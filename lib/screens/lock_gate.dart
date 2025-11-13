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
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Якщо PIN ще не створено → просто запускаємо додаток
    if (_savedPin == null) {
      return widget.child;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Введи PIN"),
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
                labelText: "PIN-код",
                errorText: _wrongPin ? "Невірний PIN" : null,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _checkPin,
              child: const Text("Увійти"),
            )
          ],
        ),
      ),
    );
  }
}
