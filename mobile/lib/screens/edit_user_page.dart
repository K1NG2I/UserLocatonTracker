import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../models/models.dart';

class EditUserPage extends StatefulWidget {
  const EditUserPage({super.key, required this.api, required this.user, required this.ranks});

  final ApiClient api;
  final User user;
  final List<Rank> ranks;

  @override
  State<EditUserPage> createState() => _EditUserPageState();
}

class _EditUserPageState extends State<EditUserPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _usernameController;
  final _passwordController = TextEditingController();
  final _aadhaarController = TextEditingController();
  late int _rankId;
  late bool _isActive;
  final _updatedByController = TextEditingController(text: 'admin');
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController(text: widget.user.username);
    _rankId = widget.user.rankId;
    _isActive = widget.user.isActive;
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _aadhaarController.dispose();
    _updatedByController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    try {
      final updated = await widget.api.updateUser(
        userId: widget.user.id,
        username: _usernameController.text.trim(),
        password: _passwordController.text.trim().isEmpty
            ? null
            : _passwordController.text,
        aadhaar: _aadhaarController.text.trim().isEmpty
            ? null
            : _aadhaarController.text.trim(),
        rankId: _rankId,
        isActive: _isActive,
        updatedBy: _updatedByController.text.trim(),
      );

      if (mounted) {
        Navigator.of(context).pop(updated);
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
      appBar: AppBar(title: const Text('Edit User')),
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
                decoration: const InputDecoration(labelText: 'New Password (optional)'),
                obscureText: true,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _aadhaarController,
                decoration: const InputDecoration(labelText: 'New Aadhaar (optional)'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: _rankId,
                decoration: const InputDecoration(labelText: 'Rank'),
                items: widget.ranks
                    .map((rank) => DropdownMenuItem(
                          value: rank.id,
                          child: Text(rank.name),
                        ))
                    .toList(),
                onChanged: (value) => setState(() => _rankId = value ?? _rankId),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                title: const Text('Active'),
                value: _isActive,
                onChanged: (value) => setState(() => _isActive = value),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _updatedByController,
                decoration: const InputDecoration(labelText: 'Updated By'),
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
                    : const Text('Save Changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
