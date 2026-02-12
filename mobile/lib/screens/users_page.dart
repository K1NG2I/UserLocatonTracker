import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../models/models.dart';
import 'add_user_page.dart';
import 'edit_user_page.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({
    super.key,
    required this.api,
    required this.isAdmin,
    required this.currentUser,
    required this.ranks,
  });

  final ApiClient api;
  final bool isAdmin;
  final User currentUser;
  final List<Rank> ranks;

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  late Future<List<User>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.api.fetchUsers();
  }

  Future<void> _reload() async {
    setState(() {
      _future = widget.api.fetchUsers();
    });
  }

  Future<void> _openAddUser() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddUserPage(api: widget.api),
      ),
    );

    if (created == true) {
      await _reload();
    }
  }

  Future<void> _openEditUser(User user) async {
    final updated = await Navigator.of(context).push<User?>(
      MaterialPageRoute(
        builder: (_) => EditUserPage(
          api: widget.api,
          user: user,
          ranks: widget.ranks,
        ),
      ),
    );
    if (updated != null) {
      await _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _reload,
        child: FutureBuilder<List<User>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return ListView(
                children: [
                  const SizedBox(height: 120),
                  Center(child: Text('Error: ${snapshot.error}')),
                ],
              );
            }

            final users = _filterUsers(snapshot.data ?? []);
            if (users.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(child: Text('No users yet.')),
                ],
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
              itemCount: users.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final user = users[index];
                return Card(
                  child: ListTile(
                    title: Text(user.username),
                    subtitle: Text('Rank: ${user.rankId}  Aadhaar: ${user.aadhaarMasked}'),
                    onTap: widget.isAdmin ? () => _openEditUser(user) : null,
                    trailing: Icon(
                      user.isActive ? Icons.check_circle : Icons.cancel,
                      color: user.isActive ? Colors.green : Colors.red,
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: widget.isAdmin
          ? Padding(
              padding: const EdgeInsets.only(bottom: 74),
              child: FloatingActionButton(
                onPressed: _openAddUser,
                child: const Icon(Icons.person_add),
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  List<User> _filterUsers(List<User> users) {
    if (widget.isAdmin) return users;

    final rankOrder = {for (final rank in widget.ranks) rank.id: rank.sortOrder};
    final currentSort = rankOrder[widget.currentUser.rankId] ?? 999;

    return users.where((u) {
      final sort = rankOrder[u.rankId] ?? 999;
      return sort > currentSort;
    }).toList();
  }
}
