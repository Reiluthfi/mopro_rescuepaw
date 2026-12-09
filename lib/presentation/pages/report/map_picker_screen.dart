import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class PickedLocationResult {
  final LatLng coordinates;
  final String addressText;

  const PickedLocationResult({
    required this.coordinates,
    required this.addressText,
  });
}

class MapPickerScreen extends StatefulWidget {
  final LatLng? initialPosition;

  const MapPickerScreen({super.key, this.initialPosition});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  final MapController _mapController = MapController();
  late LatLng _selectedPoint;
  final _alamatCtrl = TextEditingController();
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    _selectedPoint = widget.initialPosition ?? const LatLng(-6.9730, 107.6303);
    _alamatCtrl.text =
        'Titik Peta (${_selectedPoint.latitude.toStringAsFixed(5)}, ${_selectedPoint.longitude.toStringAsFixed(5)})';
  }

  @override
  void dispose() {
    _alamatCtrl.dispose();
    super.dispose();
  }

  Future<void> _useCurrentGps() async {
    setState(() => _locating = true);
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Izin lokasi ditolak. Silakan ketuk titik pada peta secara manual.'),
            ),
          );
        }
        return;
      }

      final pos = await Geolocator.getCurrentPosition();
      final next = LatLng(pos.latitude, pos.longitude);
      setState(() {
        _selectedPoint = next;
        _alamatCtrl.text =
            'Lokasi GPS (${next.latitude.toStringAsFixed(5)}, ${next.longitude.toStringAsFixed(5)})';
      });
      _mapController.move(next, 16);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal mengambil GPS. Ketuk peta untuk menandai titik lokasi.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _confirmLocation() {
    final text = _alamatCtrl.text.trim().isEmpty
        ? 'Koordinat (${_selectedPoint.latitude.toStringAsFixed(5)}, ${_selectedPoint.longitude.toStringAsFixed(5)})'
        : _alamatCtrl.text.trim();

    Navigator.of(context).pop(
      PickedLocationResult(
        coordinates: _selectedPoint,
        addressText: text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tandai Lokasi Penemuan'),
        actions: [
          IconButton(
            tooltip: 'Gunakan Lokasi Saya',
            icon: _locating
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location),
            onPressed: _locating ? null : _useCurrentGps,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _selectedPoint,
                initialZoom: 15.5,
                onTap: (_, latLng) {
                  setState(() {
                    _selectedPoint = latLng;
                    _alamatCtrl.text =
                        'Titik Peta (${latLng.latitude.toStringAsFixed(5)}, ${latLng.longitude.toStringAsFixed(5)})';
                  });
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.mopro_rescuepaw',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _selectedPoint,
                      width: 48,
                      height: 48,
                      child: const Icon(
                        Icons.location_pin,
                        color: Colors.red,
                        size: 46,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              boxShadow: const [
                BoxShadow(blurRadius: 8, color: Colors.black12),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Ketuk peta untuk memindahkan pin, lalu lengkapi patokan lokasi:',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _alamatCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Patokan / Nama Jalan Lokasi',
                    prefixIcon: Icon(Icons.place_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _confirmLocation,
                  icon: const Icon(Icons.check),
                  label: const Text('Konfirmasi Titik Lokasi'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}