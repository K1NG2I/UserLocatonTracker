import 'package:flutter/material.dart';

import '../api/api_client.dart';

class AddLoginLogPage extends StatefulWidget {
  const AddLoginLogPage({super.key, required this.api, required this.userId});

  final ApiClient api;
  final int userId;

  @override
  State<AddLoginLogPage> createState() => _AddLoginLogPageState();
}

class _AddLoginLogPageState extends State<AddLoginLogPage> {
  final _formKey = GlobalKey<FormState>();
  final _createdByController = TextEditingController(text: 'admin');
  bool _isLoggedIn = true;
  bool _includeLoggedOut = false;
  bool _submitting = false;

  @override
  void dispose() {
    _createdByController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    try {
      final now = DateTime.now().toUtc();
      await widget.api.createLoginLog(
        userId: widget.userId,
        loggedInAt: now,
        loggedOutAt: _includeLoggedOut ? now : null,
        isLoggedIn: _isLoggedIn,
        createdBy: _createdByController.text.trim(),
      );
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (err) {
      _showMessage(err.toString());
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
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
      appBar: AppBar(title: const Text('Add Login Log')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              SwitchListTile(
                title: const Text('Is Logged In'),
                value: _isLoggedIn,
                onChanged: (value) => setState(() => _isLoggedIn = value),
              ),
              SwitchListTile(
                title: const Text('Include Logged Out Time (now)'),
                value: _includeLoggedOut,
                onChanged: (value) => setState(() => _includeLoggedOut = value),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _createdByController,
                decoration: const InputDecoration(labelText: 'Created By'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Required'
                    : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save Log'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
