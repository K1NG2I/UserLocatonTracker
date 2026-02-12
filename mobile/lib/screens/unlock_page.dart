import 'package:flutter/material.dart';

class UnlockPage extends StatefulWidget {
  const UnlockPage({
    super.key,
    required this.username,
    required this.hasPin,
    required this.onBiometricUnlock,
    required this.onPinUnlock,
    required this.onUsePasswordInstead,
  });

  final String username;
  final bool hasPin;
  final Future<void> Function() onBiometricUnlock;
  final Future<void> Function(String pin) onPinUnlock;
  final VoidCallback onUsePasswordInstead;

  @override
  State<UnlockPage> createState() => _UnlockPageState();
}

class _UnlockPageState extends State<UnlockPage> {
  final _pinController = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _unlockBiometric() async {
    setState(() => _busy = true);
    try {
      await widget.onBiometricUnlock();
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err.toString())),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _unlockPin() async {
    setState(() => _busy = true);
    try {
      await widget.onPinUnlock(_pinController.text.trim());
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err.toString())),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0B10),
      body: Center(
        child: Container(
          width: 360,
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock, color: Color(0xFFBFC2CC), size: 42),
              const SizedBox(height: 10),
              Text('Welcome back, ${widget.username}',
                  style: const TextStyle(color: Color(0xFFE6E7EB), fontSize: 18)),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: _busy ? null : _unlockBiometric,
                icon: const Icon(Icons.fingerprint),
                label: const Text('Unlock with Biometric'),
              ),
              if (widget.hasPin) ...[
                const SizedBox(height: 16),
                TextField(
                  controller: _pinController,
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  maxLength: 6,
                  decoration: const InputDecoration(
                    labelText: 'PIN',
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: _busy ? null : _unlockPin,
                  child: const Text('Unlock with PIN'),
                ),
              ],
              const SizedBox(height: 10),
              TextButton(
                onPressed: _busy ? null : widget.onUsePasswordInstead,
                child: const Text('Use password login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
