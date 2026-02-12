import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../models/models.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    required this.api,
    required this.onLoggedIn,
    this.initialUsername,
  });

  final ApiClient api;
  final Future<void> Function({
    required User user,
    required String username,
    required String password,
    required bool rememberMe,
    String? quickPin,
  }) onLoggedIn;
  final String? initialUsername;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _usernameController;
  final _passwordController = TextEditingController();
  final _quickPinController = TextEditingController();

  bool _submitting = false;
  bool _rememberMe = true;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController(text: widget.initialUsername ?? '');
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _quickPinController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      final username = _usernameController.text.trim();
      final password = _passwordController.text;
      final user = await widget.api.login(username: username, password: password);
      await widget.onLoggedIn(
        user: user,
        username: username,
        password: password,
        rememberMe: _rememberMe,
        quickPin: _rememberMe && _quickPinController.text.trim().isNotEmpty
            ? _quickPinController.text.trim()
            : null,
      );
    } catch (err) {
      _showMessage(err.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _openRegister() async {
    final user = await Navigator.of(context).push<User?>(
      MaterialPageRoute(builder: (_) => RegisterPage(api: widget.api)),
    );
    if (user != null) {
      _showMessage('Registered. Please login with your new credentials.');
      _usernameController.text = user.username;
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: const Color(0xFF0B0B10),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF11131A), Color(0xFF0B0B10), Color(0xFF151821)],
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final cardWidth = math.min(420.0, constraints.maxWidth - 24);
                final cardHeight = math.min(
                  540.0,
                  math.max(460.0, constraints.maxHeight * 0.82),
                );

                return Center(
                  child: SizedBox(
                    width: cardWidth,
                    height: cardHeight,
                    child: Container(
                      margin: const EdgeInsets.all(12),
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.35),
                            blurRadius: 30,
                            offset: const Offset(0, 14),
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Sign In',
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFEFF0F3),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Expanded(
                              child: SingleChildScrollView(
                                child: Column(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.20),
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: Colors.white.withValues(alpha: 0.10),
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          TextFormField(
                                            controller: _usernameController,
                                            decoration: const InputDecoration(
                                              labelText: 'Username',
                                              prefixIcon: Icon(Icons.person_outline),
                                              border: InputBorder.none,
                                              contentPadding: EdgeInsets.symmetric(
                                                horizontal: 14,
                                                vertical: 16,
                                              ),
                                            ),
                                            validator: (value) =>
                                                value == null || value.trim().isEmpty
                                                    ? 'Required'
                                                    : null,
                                          ),
                                          Divider(
                                            height: 1,
                                            color: Colors.white.withValues(alpha: 0.12),
                                          ),
                                          TextFormField(
                                            controller: _passwordController,
                                            decoration: const InputDecoration(
                                              labelText: 'Password',
                                              prefixIcon: Icon(Icons.lock_outline),
                                              border: InputBorder.none,
                                              contentPadding: EdgeInsets.symmetric(
                                                horizontal: 14,
                                                vertical: 16,
                                              ),
                                            ),
                                            obscureText: true,
                                            validator: (value) =>
                                                value == null || value.isEmpty
                                                    ? 'Required'
                                                    : null,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    SwitchListTile.adaptive(
                                      value: _rememberMe,
                                      onChanged: (value) => setState(() => _rememberMe = value),
                                      contentPadding: EdgeInsets.zero,
                                      title: const Text('Remember me'),
                                    ),
                                    if (_rememberMe)
                                      TextFormField(
                                        controller: _quickPinController,
                                        keyboardType: TextInputType.number,
                                        maxLength: 6,
                                        decoration: const InputDecoration(
                                          labelText: 'Quick unlock PIN (optional)',
                                          counterText: '',
                                        ),
                                        validator: (value) {
                                          if (!_rememberMe ||
                                              (value == null || value.isEmpty)) {
                                            return null;
                                          }
                                          if (value.length < 4) return 'Min 4 digits';
                                          return null;
                                        },
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _submitting ? null : _login,
                                child: _submitting
                                    ? const SizedBox(
                                        height: 18,
                                        width: 18,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : const Text('Login'),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.center,
                              child: TextButton(
                                onPressed: _openRegister,
                                child: const Text('Register'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
