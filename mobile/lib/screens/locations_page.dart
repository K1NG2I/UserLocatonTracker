import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../models/models.dart';
import 'add_location_page.dart';

class LocationsPage extends StatefulWidget {
  const LocationsPage({super.key, required this.api});

  final ApiClient api;

  @override
  State<LocationsPage> createState() => _LocationsPageState();
}

class _LocationsPageState extends State<LocationsPage> {
  List<User> _users = [];
  int? _selectedUserId;
  bool _loadingUsers = true;
  Future<List<LocationEntry>>? _locationsFuture;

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
          _locationsFuture = widget.api.fetchLocations(_selectedUserId!);
        }
      });
    } catch (err) {
      setState(() => _loadingUsers = false);
      _showMessage(err.toString());
    }
  }

  Future<void> _reloadLocations() async {
    if (_selectedUserId == null) return;
    setState(() {
      _locationsFuture = widget.api.fetchLocations(_selectedUserId!);
    });
  }

  Future<void> _openAddLocation() async {
    if (_selectedUserId == null) {
      _showMessage('Select a user first');
      return;
    }

    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddLocationPage(
          api: widget.api,
          userId: _selectedUserId!,
        ),
      ),
    );

    if (created == true) {
      await _reloadLocations();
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
                          _locationsFuture = widget.api.fetchLocations(value);
                        }
                      });
                    },
                  ),
          ),
          Expanded(
            child: _locationsFuture == null
                ? const Center(child: Text('Select a user to view locations.'))
                : FutureBuilder<List<LocationEntry>>(
                    future: _locationsFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snapshot.hasError) {
                        return Center(child: Text('Error: ${snapshot.error}'));
                      }

                      final locations = snapshot.data ?? [];
                      if (locations.isEmpty) {
                        return const Center(child: Text('No locations yet.'));
                      }

                      return RefreshIndicator(
                        onRefresh: _reloadLocations,
                        child: ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: locations.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final loc = locations[index];
                            return Card(
                              child: ListTile(
                                title: Text('${loc.latitude}, ${loc.longitude}'),
                                subtitle: Text(loc.label ?? 'No label'),
                                trailing: Text(
                                  '${loc.capturedOn.toLocal()}',
                                  style: const TextStyle(fontSize: 12),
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
        onPressed: _openAddLocation,
        child: const Icon(Icons.add_location_alt),
      ),
    );
  }
}
