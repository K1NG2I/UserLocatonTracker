import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../models/models.dart';

class UserLogsPage extends StatefulWidget {
  const UserLogsPage({
    super.key,
    required this.api,
    required this.currentUser,
    required this.ranks,
  });

  final ApiClient api;
  final User currentUser;
  final List<Rank> ranks;

  @override
  State<UserLogsPage> createState() => _UserLogsPageState();
}

class _UserLogsPageState extends State<UserLogsPage> {
  List<User> _users = [];
  int? _selectedUserId;
  bool _loadingUsers = true;
  bool _loadingLogs = false;

  DateTime _from = DateTime.now().subtract(const Duration(hours: 24));
  DateTime _to = DateTime.now();

  List<UserActivityLog> _logs = [];

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _loadingUsers = true);
    try {
      final users = await widget.api.fetchUsers();
      final filteredUsers = _filterUsers(users);

      if (!mounted) return;
      setState(() {
        _users = filteredUsers;
        _selectedUserId = filteredUsers.isNotEmpty ? filteredUsers.first.id : null;
        _logs = [];
      });

      await _loadLogs();
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load users: $err')),
      );
    } finally {
      if (mounted) setState(() => _loadingUsers = false);
    }
  }

  Future<void> _loadLogs() async {
    if (_selectedUserId == null) {
      setState(() => _logs = []);
      return;
    }

    setState(() => _loadingLogs = true);

    try {
      final logs = await widget.api.fetchUserActivityLogs(
        userId: _selectedUserId!,
        requesterUserId: widget.currentUser.id,
        from: _from,
        to: _to,
      );
      if (!mounted) return;
      setState(() => _logs = logs);
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load logs: $err')),
      );
    } finally {
      if (mounted) setState(() => _loadingLogs = false);
    }
  }

  Future<void> _pickFrom() async {
    final selected = await _pickDateTime(_from);
    if (selected == null) return;
    setState(() => _from = selected);
    await _loadLogs();
  }

  Future<void> _pickTo() async {
    final selected = await _pickDateTime(_to);
    if (selected == null) return;
    setState(() => _to = selected);
    await _loadLogs();
  }

  Future<DateTime?> _pickDateTime(DateTime initial) async {
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return null;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null) return null;

    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          if (_loadingUsers)
            const LinearProgressIndicator()
          else
            DropdownButtonFormField<int>(
              initialValue: _selectedUserId,
              decoration: const InputDecoration(labelText: 'User'),
              items: _users
                  .map((user) => DropdownMenuItem<int>(
                        value: user.id,
                        child: Text(user.username),
                      ))
                  .toList(),
              onChanged: (value) async {
                setState(() => _selectedUserId = value);
                await _loadLogs();
              },
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _pickFrom,
                  child: Text('From: ${_formatDateTime(_from)}'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: _pickTo,
                  child: Text('To: ${_formatDateTime(_to)}'),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: _loadLogs,
                icon: const Icon(Icons.refresh),
                tooltip: 'Refresh',
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _loadingLogs
                ? const Center(child: CircularProgressIndicator())
                : _logs.isEmpty
                    ? const Center(child: Text('No logs in selected time period.'))
                    : ListView.separated(
                        itemCount: _logs.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final log = _logs[index];
                          return Card(
                            child: ListTile(
                              leading: Icon(_iconFor(log.eventType)),
                              title: Text(_titleFor(log)),
                              subtitle: Text(_formatDateTime(log.eventTime.toLocal())),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  bool _isAdmin() {
    final rank = widget.ranks.firstWhere(
      (r) => r.id == widget.currentUser.rankId,
      orElse: () => Rank(id: -1, name: 'unknown', sortOrder: 999),
    );
    return rank.name == 'rank1' || rank.sortOrder == 1;
  }

  List<User> _filterUsers(List<User> users) {
    if (_isAdmin()) return users;

    final rankOrder = {for (final rank in widget.ranks) rank.id: rank.sortOrder};
    final currentSort = rankOrder[widget.currentUser.rankId] ?? 999;

    return users.where((u) {
      final targetSort = rankOrder[u.rankId] ?? 999;
      return u.id == widget.currentUser.id || targetSort > currentSort;
    }).toList();
  }

  String _formatDateTime(DateTime dt) {
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '${dt.year}-$m-$d $h:$min';
  }

  IconData _iconFor(String eventType) {
    switch (eventType) {
      case 'login_on':
        return Icons.login;
      case 'login_off':
        return Icons.logout;
      case 'location':
        return Icons.location_on;
      default:
        return Icons.info_outline;
    }
  }

  String _titleFor(UserActivityLog log) {
    switch (log.eventType) {
      case 'login_on':
        return 'Power ON';
      case 'login_off':
        return 'Power OFF';
      case 'location':
        return 'Location sent (${log.latitude?.toStringAsFixed(5)}, ${log.longitude?.toStringAsFixed(5)})';
      default:
        return log.eventType;
    }
  }
}
