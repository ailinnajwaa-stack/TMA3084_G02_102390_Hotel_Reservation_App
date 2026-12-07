import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:free_map/free_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

final mapTilerKey = dotenv.env['MAPTILER_KEY'] ?? '';
const fcsit = LatLng(1.46829, 110.42905);

class MapPage extends StatefulWidget {
  const MapPage({super.key});
  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  late final MapController _map;
  LatLng? _me;

  @override
  void initState() {
    super.initState();
    _map = MapController();
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  void _msg(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<Position?> _getPosition() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      _msg('Location is turned off. Please turn on GPS.');
      return null;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      _msg('Location permission denied. Allow it in Settings to use Locate me.');
      return null;
    }
    return Geolocator.getCurrentPosition();
  }

  Future<void> _locateMe() async {
    final pos = await _getPosition();
    if (pos == null) return;
    final me = LatLng(pos.latitude, pos.longitude);
    if (!mounted) return;
    setState(() => _me = me);
    _map.move(me, 16);
    await _showNearest(me);
  }

  Future<void> _showNearest(LatLng me) async {
    final snap = await FirebaseFirestore.instance.collection('hotels').get();
    String? bestName;
    double? best;
    for (final doc in snap.docs) {
      final d = doc.data();
      final lat = (d['latitude'] as num?)?.toDouble();
      final lng = (d['longitude'] as num?)?.toDouble();
      if (lat == null || lng == null) continue;
      final meters =
          Geolocator.distanceBetween(me.latitude, me.longitude, lat, lng);
      if (best == null || meters < best) {
        best = meters;
        bestName = d['name']?.toString() ?? 'Hotel';
      }
    }
    if (best == null) {
      _msg('No hotels found.');
      return;
    }
    final away = best >= 1000
        ? '${(best / 1000).toStringAsFixed(1)} km'
        : '${best.round()} m';
    _msg('Nearest hotel: $bestName ($away away)');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hotel Map')),
      body: FlutterMap(
        mapController: _map,
        options: MapOptions(
          initialCenter: fcsit,
          initialZoom: 15,
          minZoom: 10,
          maxZoom: 20,
        ),
        children: [
          TileLayer(
            urlTemplate:
                'https://api.maptiler.com/maps/openstreetmap/256/{z}/{x}/{y}.jpg'
                '?key=$mapTilerKey',
            userAgentPackageName: 'com.example.hotel_reservation_app',
          ),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance.collection('hotels').snapshots(),
            builder: (context, snap) {
              if (snap.hasError) {
                debugPrint('Firestore error: ${snap.error}');
              }
              final markers = <Marker>[];
              for (final doc in snap.data?.docs ?? []) {
                final d = doc.data();
                final lat = (d['latitude'] as num?)?.toDouble();
                final lng = (d['longitude'] as num?)?.toDouble();
                if (lat == null || lng == null) continue;
                markers.add(
                  Marker(
                    point: LatLng(lat, lng),
                    width: 40,
                    height: 40,
                    child: Tooltip(
                      message: d['name']?.toString() ?? 'Hotel',
                      child: const Icon(
                        Icons.hotel,
                        color: Colors.red,
                        size: 36,
                      ),
                    ),
                  ),
                );
              }
              final me = _me;
              if (me != null) {
                markers.add(
                  Marker(
                    point: me,
                    width: 40,
                    height: 40,
                    child: const Tooltip(
                      message: 'You are here',
                      child: Icon(
                        Icons.person_pin_circle,
                        color: Colors.blue,
                        size: 36,
                      ),
                    ),
                  ),
                );
              }
              return MarkerLayer(markers: markers);
            },
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.small(
            heroTag: 'locate',
            tooltip: 'Locate me',
            onPressed: _locateMe,
            child: const Icon(Icons.my_location),
          ),
          const SizedBox(height: 8),
          FloatingActionButton.small(
            heroTag: 'zoomIn',
            tooltip: 'Zoom in',
            onPressed: () =>
                _map.move(_map.camera.center, _map.camera.zoom + 1),
            child: const Icon(Icons.add),
          ),
          const SizedBox(height: 8),
          FloatingActionButton.small(
            heroTag: 'zoomOut',
            tooltip: 'Zoom out',
            onPressed: () =>
                _map.move(_map.camera.center, _map.camera.zoom - 1),
            child: const Icon(Icons.remove),
          ),
          const SizedBox(height: 8),
          FloatingActionButton.small(
            heroTag: 'home',
            tooltip: 'Back to FCSIT',
            onPressed: () => _map.move(fcsit, 15),
            child: const Icon(Icons.school),
          ),
        ],
      ),
    );
  }
}