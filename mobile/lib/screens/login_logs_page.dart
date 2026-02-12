import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../models/models.dart';
import 'add_login_log_page.dart';

class LoginLogsPage extends StatefulWidget {
  const LoginLogsPage({super.key, required this.api});

  final ApiClient api;

  @override
  State<LoginLogsPage> createState() => _LoginLogsPageState();
}

class _LoginLogsPageState extends State<LoginLogsPage> {
  List<User> _users = [];
  int? _selectedUserId;
  bool _loadingUsers = true;
  Future<List<LoginLog>>? _logsFuture;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _loadingUsers = true);
    try {
      final users = await widget.api.fetchUsers();
      setState(() {
        _users = users;
        _loadingUsers = false;
        if (_selectedUserId == null && users.isNotEmpty) {
          _selectedUserId = users.first.id;
          _logsFuture = widget.api.fetchLoginLogs(_selectedUserId!);
        }
      });
    } catch (err) {
      setState(() => _loadingUsers = false);
      _showMessage(err.toString());
    }
  }

  Future<void> _reloadLogs() async {
    if (_selectedUserId == null) return;
    setState(() {
      _logsFuture = widget.api.fetchLoginLogs(_selectedUserId!);
    });
  }

  Future<void> _openAddLog() async {
    if (_selectedUserId == null) {
      _showMessage('Select a user first');
      return;
    }

    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddLoginLogPage(
          api: widget.api,
          userId: _selectedUserId!,
        ),
      ),
    );

    if (created == true) {
      await _reloadLogs();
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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: _loadingUsers
                ? const LinearProgressIndicator()
                : DropdownButtonFormField<int>(
                    value: _selectedUserId,
                    decoration: const InputDecoration(labelText: 'User'),
                    items: _users
                        .map((user) => DropdownMenuItem(
                              value: user.id,
                              child: Text(user.username),
                            ))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedUserId = value;
                        if (value != null) {
                          _logsFuture = widget.api.fetchLoginLogs(value);
                        }
                      });
                    },
                  ),
          ),
          Expanded(
            child: _logsFuture == null
                ? const Center(child: Text('Select a user to view logs.'))
                : FutureBuilder<List<LoginLog>>(
                    future: _logsFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}'));
                      }

                      final logs = snapshot.data ?? [];
                      if (logs.isEmpty) {
                        return const Center(child: Text('No login logs yet.'));
                      }

                      return RefreshIndicator(
                        onRefresh: _reloadLogs,
                        child: ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: logs.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final log = logs[index];
                            return Card(
                              child: ListTile(
                                title: Text('Logged in: ${log.loggedInAt.toLocal()}'),
                                subtitle: Text(log.loggedOutAt == null
                                    ? 'Logged out: -'
                                    : 'Logged out: ${log.loggedOutAt!.toLocal()}'),
                                trailing: Icon(
                                  log.isLoggedIn ? Icons.login : Icons.logout,
                                  color: log.isLoggedIn ? Colors.green : Colors.grey,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddLog,
        child: const Icon(Icons.note_add),
      ),
    );
  }
}
