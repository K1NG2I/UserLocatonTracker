import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../models/models.dart';

class AddUserPage extends StatefulWidget {
  const AddUserPage({super.key, required this.api});

  final ApiClient api;

  @override
  State<AddUserPage> createState() => _AddUserPageState();
}

class _AddUserPageState extends State<AddUserPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _aadhaarController = TextEditingController();
  final _createdByController = TextEditingController(text: 'admin');

  int? _rankId;
  bool _submitting = false;
  late Future<List<Rank>> _ranksFuture;

  @override
  void initState() {
    super.initState();
    _ranksFuture = widget.api.fetchRanks();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _aadhaarController.dispose();
    _createdByController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_rankId == null) {
      _showMessage('Please select a rank');
      return;
    }

    setState(() => _submitting = true);
    try {
      await widget.api.createUser(
        username: _usernameController.text.trim(),
        password: _passwordController.text,
        aadhaar: _aadhaarController.text.trim(),
        rankId: _rankId!,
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
      appBar: AppBar(title: const Text('Create User')),
      body: FutureBuilder<List<Rank>>(
        future: _ranksFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final ranks = snapshot.data ?? [];
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  TextFormField(
                    controller: _usernameController,
                    decoration: const InputDecoration(labelText: 'Username'),
                    validator: (value) =>
                        value == null || value.trim().length < 3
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
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    value: _rankId,
                    decoration: const InputDecoration(labelText: 'Rank'),
                    items: ranks
                        .map((rank) => DropdownMenuItem(
                              value: rank.id,
                              child: Text(rank.name),
                            ))
                        .toList(),
                    onChanged: (value) => setState(() => _rankId = value),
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
                        : const Text('Create User'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
