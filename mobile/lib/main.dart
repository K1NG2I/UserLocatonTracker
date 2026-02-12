import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api/api_client.dart';
import 'models/models.dart';
import 'screens/home_page.dart';
import 'screens/login_page.dart';
import 'screens/unlock_page.dart';

void main() {
  runApp(const UserLocationTrackerApp());
}

class UserLocationTrackerApp extends StatefulWidget {
  const UserLocationTrackerApp({super.key});

  @override
  State<UserLocationTrackerApp> createState() => _UserLocationTrackerAppState();
}

class _UserLocationTrackerAppState extends State<UserLocationTrackerApp> {
  static const _rememberKey = 'remember_me';
  static const _lastUserKey = 'last_username';
  static const _savedUserKey = 'saved_username';
  static const _savedPassKey = 'saved_password';
  static const _savedPinKey = 'saved_pin';

  final ApiClient _api = ApiClient.create();
  final LocalAuthentication _localAuth = LocalAuthentication();

  User? _currentUser;
  List<Rank> _ranks = [];

  bool _bootstrapped = false;
  bool _showUnlock = false;
  bool _rememberEnabled = false;
  bool _hasSavedPin = false;
  String? _rememberedUsername;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'User Location Tracker',
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0B10),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFE6E7EB),
          secondary: Color(0xFF9EA3B0),
          surface: Color(0xFF11141B),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white.withValues(alpha: 0.08),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFC9CDD8)),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2A2E38),
            foregroundColor: const Color(0xFFEFF0F3),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
      home: _buildHome(),
    );
  }

  Widget _buildHome() {
    if (!_bootstrapped) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_currentUser != null) {
      return HomePage(
        api: _api,
        currentUser: _currentUser!,
        ranks: _ranks,
        onLogout: _onLogout,
      );
    }

    if (_showUnlock && _rememberedUsername != null) {
      return UnlockPage(
        username: _rememberedUsername!,
        hasPin: _hasSavedPin,
        onBiometricUnlock: _unlockWithBiometric,
        onPinUnlock: _unlockWithPin,
        onUsePasswordInstead: () {
          setState(() => _showUnlock = false);
        },
      );
    }

    return LoginPage(
      api: _api,
      initialUsername: _rememberedUsername,
      onLoggedIn: _onLoggedIn,
    );
  }

  Future<void> _bootstrap() async {
    final prefs = await SharedPreferences.getInstance();
    final remember = prefs.getBool(_rememberKey) ?? false;
    final username = prefs.getString(_lastUserKey);
    final savedPin = prefs.getString(_savedPinKey);

    if (mounted) {
      setState(() {
        _rememberEnabled = remember;
        _rememberedUsername = username;
        _hasSavedPin = savedPin != null && savedPin.isNotEmpty;
        _showUnlock = remember && username != null;
        _bootstrapped = true;
      });
    }
  }

  Future<void> _onLoggedIn({
    required User user,
    required String username,
    required String password,
    required bool rememberMe,
    String? quickPin,
  }) async {
    final ranks = await _api.fetchRanks();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_rememberKey, rememberMe);
    await prefs.setString(_lastUserKey, username);

    if (rememberMe) {
      await prefs.setString(_savedUserKey, username);
      await prefs.setString(_savedPassKey, password);
      await prefs.setString(_savedPinKey, quickPin ?? '');
    } else {
      await prefs.remove(_savedUserKey);
      await prefs.remove(_savedPassKey);
      await prefs.remove(_savedPinKey);
    }

    if (mounted) {
      setState(() {
        _currentUser = user;
        _ranks = ranks;
        _rememberedUsername = username;
        _rememberEnabled = rememberMe;
        _hasSavedPin = rememberMe && quickPin != null && quickPin.isNotEmpty;
        _showUnlock = false;
      });
    }
  }

  Future<void> _onLogout() async {
    if (mounted) {
      setState(() {
        _currentUser = null;
        _ranks = [];
        _showUnlock = _rememberEnabled && _rememberedUsername != null;
      });
    }
  }

  Future<void> _unlockWithBiometric() async {
    final canCheck = await _localAuth.canCheckBiometrics;
    final isSupported = await _localAuth.isDeviceSupported();
    if (!canCheck && !isSupported) {
      throw Exception('Biometric authentication not available');
    }

    final didAuth = await _localAuth.authenticate(
      localizedReason: 'Unlock User Location Tracker',
      options: const AuthenticationOptions(biometricOnly: false),
    );

    if (!didAuth) {
      throw Exception('Authentication cancelled');
    }

    await _loginFromStorage();
  }

  Future<void> _unlockWithPin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    final savedPin = prefs.getString(_savedPinKey);
    if (savedPin == null || savedPin.isEmpty) {
      throw Exception('PIN is not set');
    }
    if (pin != savedPin) {
      throw Exception('Invalid PIN');
    }

    await _loginFromStorage();
  }

  Future<void> _loginFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString(_savedUserKey);
    final password = prefs.getString(_savedPassKey);

    if (username == null || password == null) {
      throw Exception('Saved login not found');
    }

    final user = await _api.login(username: username, password: password);
    final ranks = await _api.fetchRanks();

    if (mounted) {
      setState(() {
        _currentUser = user;
        _ranks = ranks;
        _showUnlock = false;
      });
    }
  }
}
