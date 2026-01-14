import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// A full-screen map view that displays a location with interactive controls.
///
/// Created by: syed-uzair-hashmi
/// Last modified: 2025-09-02 02:08:51
class FullMapScreen extends StatefulWidget {
  final double lat;
  final double lng;
  final String? locationName;

  const FullMapScreen({
    super.key,
    required this.lat,
    required this.lng,
    this.locationName,
  });

  @override
  State<FullMapScreen> createState() => _FullMapScreenState();
}

class _FullMapScreenState extends State<FullMapScreen> {
  late final MapController _mapController;
  double _currentZoom = 14.0;
  bool _isMapTypeNormal = true;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: Stack(
        children: [_buildMap(), _buildMapControls(), _buildLocationCard()],
      ),
      floatingActionButton: _buildMyLocationButton(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      title: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          widget.locationName ?? "Location",
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      centerTitle: true,
    );
  }

  Widget _buildMap() {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: LatLng(widget.lat, widget.lng),
        initialZoom: _currentZoom,
        minZoom: 3,
        maxZoom: 18,
        onTap: (_, __) {
          // Hide keyboard or any overlays if needed
          FocusScope.of(context).unfocus();
        },
      ),
      children: [
        TileLayer(
          urlTemplate: _isMapTypeNormal
              ? "https://tile.openstreetmap.org/{z}/{x}/{y}.png"
              : "https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}",
          subdomains: const ['a', 'b', 'c'],
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: LatLng(widget.lat, widget.lng),
              width: 60,
              height: 60,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 800),
                builder: (context, value, child) {
                  return Transform.translate(
                    offset: Offset(0, -10 * value),
                    child: Icon(
                      Icons.location_on,
                      color: Colors.red.withOpacity(value),
                      size: 40,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMapControls() {
    return Positioned(
      right: 16,
      top: MediaQuery.of(context).padding.top + 80,
      child: Column(
        children: [
          _buildControlButton(
            icon: _isMapTypeNormal ? Icons.map : Icons.satellite,
            tooltip: 'Change map type',
            onPressed: () {
              setState(() => _isMapTypeNormal = !_isMapTypeNormal);
              HapticFeedback.lightImpact();
            },
          ),
          const SizedBox(height: 8),
          _buildControlButton(
            icon: Icons.add,
            tooltip: 'Zoom in',
            onPressed: () {
              _currentZoom = (_currentZoom + 1).clamp(3.0, 18.0);
              _mapController.move(LatLng(widget.lat, widget.lng), _currentZoom);
              HapticFeedback.lightImpact();
            },
          ),
          const SizedBox(height: 8),
          _buildControlButton(
            icon: Icons.remove,
            tooltip: 'Zoom out',
            onPressed: () {
              _currentZoom = (_currentZoom - 1).clamp(3.0, 18.0);
              _mapController.move(LatLng(widget.lat, widget.lng), _currentZoom);
              HapticFeedback.lightImpact();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(icon),
        onPressed: onPressed,
        tooltip: tooltip,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildLocationCard() {
    return Positioned(
      bottom: 16,
      left: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.locationName ?? 'Selected Location',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.location_on, size: 16, color: Colors.red),
                const SizedBox(width: 4),
                Text(
                  '${widget.lat.toStringAsFixed(6)}, ${widget.lng.toStringAsFixed(6)}',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () {
                    // Implement navigation functionality
                    _showComingSoon(context, "Navigation");
                  },
                  icon: const Icon(Icons.directions),
                  label: const Text('Directions'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMyLocationButton() {
    return FloatingActionButton(
      onPressed: () {
        _mapController.move(LatLng(widget.lat, widget.lng), _currentZoom);
        HapticFeedback.lightImpact();
      },
      backgroundColor: Colors.white,
      child: const Icon(Icons.my_location, color: Colors.black87),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature coming soon!'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }
}
