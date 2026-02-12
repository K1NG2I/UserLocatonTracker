import 'dart:ui';

import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../models/models.dart';
import 'about_page.dart';
import 'map_page.dart';
import 'tracker_page.dart';
import 'user_logs_page.dart';
import 'users_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.api,
    required this.currentUser,
    required this.ranks,
    required this.onLogout,
  });

  final ApiClient api;
  final User currentUser;
  final List<Rank> ranks;
  final Future<void> Function() onLogout;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;
  bool _loggingOut = false;

  @override
  Widget build(BuildContext context) {
    final pages = [
      UsersPage(
        api: widget.api,
        isAdmin: _isAdmin(),
        currentUser: widget.currentUser,
        ranks: widget.ranks,
      ),
      MapPage(api: widget.api, currentUser: widget.currentUser),
      TrackerPage(api: widget.api, currentUser: widget.currentUser),
      UserLogsPage(
        api: widget.api,
        currentUser: widget.currentUser,
        ranks: widget.ranks,
      ),
      const AboutPage(),
    ];

    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('User Location Tracker'),
        actions: [
          IconButton(
            onPressed: _loggingOut ? null : _handleLogout,
            tooltip: 'Logout',
            icon: _loggingOut
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.logout, color: Color(0xFFB9BDC8)),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0D0F15), Color(0xFF08090E), Color(0xFF131722)],
          ),
        ),
        child: IndexedStack(index: _index, children: pages),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: BottomNavigationBar(
              currentIndex: _index,
              onTap: (value) => setState(() => _index = value),
              type: BottomNavigationBarType.fixed,
              showSelectedLabels: false,
              showUnselectedLabels: false,
              backgroundColor: Colors.white.withValues(alpha: 0.10),
              selectedItemColor: const Color(0xFFE5E7EC),
              unselectedItemColor: const Color(0xFF7D8292),
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Users'),
                BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Map'),
                BottomNavigationBarItem(
                    icon: Icon(Icons.power_settings_new), label: 'Tracker'),
                BottomNavigationBarItem(icon: Icon(Icons.article_outlined), label: 'Logs'),
                BottomNavigationBarItem(icon: Icon(Icons.info_outline), label: 'About'),
              ],
            ),
          ),
        ),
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

  Future<void> _handleLogout() async {
    setState(() => _loggingOut = true);
    try {
      await widget.onLogout();
    } finally {
      if (mounted) {
        setState(() => _loggingOut = false);
      }
    }
  }
}
