import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../api/api_client.dart';
import '../models/models.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key, required this.api, required this.currentUser});

  final ApiClient api;
  final User currentUser;

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  late Future<List<MapPoint>> _pointsFuture;

  @override
  void initState() {
    super.initState();
    _pointsFuture = widget.api.fetchVisibleLocations(widget.currentUser.id);
  }

  Future<void> _reload() async {
    setState(() {
      _pointsFuture = widget.api.fetchVisibleLocations(widget.currentUser.id);
    });
  }

  void _showDetails(MapPoint point) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(point.username, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('Rank ID: ${point.rankId}'),
            Text('Latitude: ${point.latitude}'),
            Text('Longitude: ${point.longitude}'),
            Text('Captured: ${point.capturedOn.toLocal()}'),
            if (point.label != null) Text('Label: ${point.label}'),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<MapPoint>>(
      future: _pointsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final points = snapshot.data ?? [];
        final center = points.isEmpty
            ? const LatLng(19.0760, 72.8777)
            : LatLng(points.first.latitude, points.first.longitude);

        return RefreshIndicator(
          onRefresh: _reload,
          child: FlutterMap(
            options: MapOptions(
              initialCenter: center,
              initialZoom: 11,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.yash.userlocationtracker',
              ),
              MarkerLayer(
                markers: points
                    .map(
                      (point) => Marker(
                        point: LatLng(point.latitude, point.longitude),
                        width: 40,
                        height: 40,
                        child: GestureDetector(
                          onTap: () => _showDetails(point),
                          child: const Icon(Icons.star, color: Colors.orange, size: 32),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        );
      },
    );
  }
}
