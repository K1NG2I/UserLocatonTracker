import 'package:flutter/material.dart';

import '../api/api_client.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, required this.api});

  final ApiClient api;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _aadhaarController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _aadhaarController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      final ranks = await widget.api.fetchRanks();
      if (ranks.isEmpty) {
        _showMessage('No ranks found');
        return;
      }
      ranks.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      final lowest = ranks.last;

      final user = await widget.api.register(
        username: _usernameController.text.trim(),
        password: _passwordController.text,
        aadhaar: _aadhaarController.text.trim(),
        rankId: lowest.id,
        createdBy: 'self',
      );

      if (mounted) {
        Navigator.of(context).pop(user);
      }
    } catch (err) {
      _showMessage(err.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _usernameController,
                decoration: const InputDecoration(labelText: 'Username'),
                validator: (value) => value == null || value.trim().length < 3
                    ? 'Min 3 characters'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
                validator: (value) => value == null || value.length < 6
                    ? 'Min 6 characters'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _aadhaarController,
                decoration: const InputDecoration(labelText: 'Aadhaar (12 digits)'),
                keyboardType: TextInputType.number,
                validator: (value) => value == null || value.trim().length < 12
                    ? 'Enter 12 digits'
                    : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitting ? null : _register,
                child: _submitting
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Register'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
