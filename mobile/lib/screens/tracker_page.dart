import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../api/api_client.dart';
import '../models/models.dart';

class TrackerPage extends StatefulWidget {
  const TrackerPage({
    super.key,
    required this.api,
    required this.currentUser,
  });

  final ApiClient api;
  final User currentUser;

  @override
  State<TrackerPage> createState() => _TrackerPageState();
}

class _TrackerPageState extends State<TrackerPage> {
  static const List<int> _intervalOptionsMinutes = [10, 30, 60];

  int _selectedMinutes = 30;
  bool _isTracking = false;
  bool _isSending = false;
  DateTime? _lastSentAt;
  String? _lastStatus;
  Timer? _timer;
  int? _activePowerLogId;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _toggleTracking() async {
    if (_isTracking) {
      await _stopTracking();
      return;
    }

    await _startTracking();
  }

  Future<void> _startTracking() async {
    setState(() => _isSending = true);

    try {
      final log = await widget.api.createLoginLog(
        userId: widget.currentUser.id,
        loggedInAt: DateTime.now().toUtc(),
        isLoggedIn: true,
        createdBy: widget.currentUser.username,
      );

      if (!mounted) return;

      setState(() {
        _activePowerLogId = log.id;
        _isTracking = true;
        _lastStatus = 'Tracking started';
      });

      await _sendCurrentLocation(showSendingState: false);
      _startTimer();
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _lastStatus = 'Failed to start: $err';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to start tracking: $err')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  Future<void> _stopTracking() async {
    _timer?.cancel();

    final logId = _activePowerLogId;
    if (logId != null) {
      try {
        await widget.api.logoutLoginLog(
          loginLogId: logId,
          updatedBy: widget.currentUser.username,
        );
      } catch (err) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to log stop event: $err')),
          );
        }
      }
    }

    if (mounted) {
      setState(() {
        _isTracking = false;
        _activePowerLogId = null;
        _lastStatus = 'Tracking stopped';
      });
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(
      Duration(minutes: _selectedMinutes),
      (_) async {
        if (!_isTracking || _isSending) return;
        await _sendCurrentLocation();
      },
    );
  }

  Future<void> _sendCurrentLocation({bool showSendingState = true}) async {
    if (showSendingState) {
      setState(() => _isSending = true);
    }

    try {
      final position = await _getPosition();
      await widget.api.createLocation(
        userId: widget.currentUser.id,
        latitude: position.latitude,
        longitude: position.longitude,
        label: 'power_tracking',
        accuracyMeters: position.accuracy,
        createdBy: widget.currentUser.username,
      );

      if (!mounted) return;
      setState(() {
        _lastSentAt = DateTime.now();
        _lastStatus = 'Location sent';
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _lastStatus = 'Send failed: $err';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Location send failed: $err')),
      );
    } finally {
      if (showSendingState && mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  Future<Position> _getPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw Exception('Location permission denied');
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permission denied forever');
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }

  void _onIntervalChanged(int? value) {
    if (value == null) return;
    setState(() => _selectedMinutes = value);
    if (_isTracking) {
      _startTimer();
      setState(() {
        _lastStatus = 'Interval updated to ${_intervalLabel(value)}';
      });
    }
  }

  String _intervalLabel(int minutes) {
    if (minutes == 60) return '1 hr';
    return '$minutes mins';
  }

  @override
  Widget build(BuildContext context) {
    final powerColor = _isTracking ? Colors.green : Colors.red;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            DropdownButtonFormField<int>(
              value: _selectedMinutes,
              decoration: const InputDecoration(
                labelText: 'Send interval',
                border: OutlineInputBorder(),
              ),
              items: _intervalOptionsMinutes
                  .map(
                    (m) => DropdownMenuItem<int>(
                      value: m,
                      child: Text(_intervalLabel(m)),
                    ),
                  )
                  .toList(),
              onChanged: _onIntervalChanged,
            ),
            const SizedBox(height: 28),
            GestureDetector(
              onTap: _isSending ? null : _toggleTracking,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  color: powerColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: powerColor.withValues(alpha: 0.35),
                      blurRadius: 20,
                      spreadRadius: 6,
                    ),
                  ],
                ),
                child: _isSending
                    ? const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : const Icon(Icons.power_settings_new,
                        color: Colors.white, size: 96),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _isTracking ? 'Tracking ON' : 'Tracking OFF',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              _lastSentAt == null
                  ? 'Last sent: -'
                  : 'Last sent: ${_lastSentAt!.toLocal()}',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              _lastStatus ?? 'Status: idle',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade700),
            ),
          ],
        ),
      ),
    );
  }
}
