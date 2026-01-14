// ignore_for_file: deprecated_member_use

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class AttractionsMap extends StatefulWidget {
  const AttractionsMap({super.key});

  @override
  State<AttractionsMap> createState() => _AttractionsMapScreenState();
}

class _AttractionsMapScreenState extends State<AttractionsMap>
    with TickerProviderStateMixin {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _fabAnimationController;
  late Animation<double> _fabAnimation;

  List<Map<String, dynamic>> _allAttractions = [];
  List<Map<String, dynamic>> _filteredAttractions = [];
  List<Marker> _markers = [];
  bool _loading = false;
  bool _isSearchVisible = false;

  @override
  void initState() {
    super.initState();
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fabAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fabAnimationController, curve: Curves.easeInOut),
    );

    _fetchAllAttractions();
    _searchController.addListener(() {
      _filterSearch(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _fabAnimationController.dispose();
    super.dispose();
  }

  Future<void> _fetchAllAttractions() async {
    setState(() => _loading = true);
    try {
      // Attractions fetch karo
      final snapshot = await FirebaseFirestore.instance
          .collection('Attractions')
          .get();

      // Cities ka map bana lo id → title
      final citySnapshot = await FirebaseFirestore.instance
          .collection('Cities')
          .get();
      final Map<String, String> cityMap = {
        for (var doc in citySnapshot.docs)
          doc.id: (doc.data()['title'] ?? '').toString(),
      };

      final List<Map<String, dynamic>> all = [];

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final name = data['name'] ?? 'Unknown';
        final image = data['image'];
        final description = data['description'] ?? '';
        final rating = data['rating'] ?? 0;
        final cityId = data['cityId'] ?? '';

        // cityId ke through title lo
        final cityTitle = cityMap[cityId] ?? 'Unknown City';

        print("Loaded attraction: $name, city: $cityTitle");

        double? lat;
        double? lng;
        final loc = data['location'];
        if (loc != null) {
          if (loc is GeoPoint) {
            lat = loc.latitude;
            lng = loc.longitude;
          } else if (loc is Map) {
            final dynamic latV = loc['lat'] ?? loc['latitude'];
            final dynamic lngV = loc['lng'] ?? loc['longitude'];
            if (latV != null && lngV != null) {
              lat = (latV as num).toDouble();
              lng = (lngV as num).toDouble();
            }
          }
        }
        if (lat == null || lng == null) continue;

        all.add({
          'id': doc.id,
          'name': name,
          'image': image,
          'description': description,
          'rating': rating,
          'cityId': cityId,
          'city': cityTitle,
          'lat': lat,
          'lng': lng,
        });
      }

      setState(() {
        _allAttractions = all;
        _filteredAttractions = all;
        _markers = _createMarkers(all);
        _loading = false;
      });
      _fabAnimationController.forward();
    } catch (e) {
      setState(() => _loading = false);
      _showErrorSnackBar("Error loading attractions: $e");
    }
  }

  List<Marker> _createMarkers(List<Map<String, dynamic>> list) {
    return list
        .map(
          (a) => Marker(
            width: 60,
            height: 60,
            point: LatLng(a['lat'], a['lng']),
            child: GestureDetector(
              onTap: () => _showAttractionBottomSheet(
                a['name'],
                a['city'],
                a['image'],
                a['description'],
                a['rating'],
                LatLng(a['lat'], a['lng']),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Color(0xFF42A5F5),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.location_on,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ),
          ),
        )
        .toList();
  }

  void _filterSearch(String query) {
    final q = query.trim().toLowerCase();

    if (q.isEmpty) {
      setState(() {
        _filteredAttractions = _allAttractions;
        _markers = _createMarkers(_allAttractions);
      });
      return;
    }

    // ✅ Ab attraction name + city title dono pe search hoga
    final results = _allAttractions.where((a) {
      final name = (a['name'] ?? '').toString().toLowerCase();
      final city = (a['city'] ?? '').toString().toLowerCase();
      return name.contains(q) || city.contains(q);
    }).toList();

    setState(() {
      _filteredAttractions = results;
      _markers = _createMarkers(results);
    });

    if (results.isNotEmpty) {
      _mapController.move(
        LatLng(results.first['lat'], results.first['lng']),
        12,
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("No results found")));
    }
  }

  void _showAttractionBottomSheet(
    String name,
    String city,
    String? image,
    String description,
    dynamic rating,
    LatLng location,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.4,
        maxChildSize: 0.8,
        minChildSize: 0.3,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Image
                    if (image != null && image.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          image,
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                height: 200,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.image_not_supported,
                                  size: 50,
                                  color: Colors.grey.shade400,
                                ),
                              ),
                        ),
                      ),
                    const SizedBox(height: 16),

                    // Title
                    Text(
                      name,
                      style: Theme.of(context).textTheme.displayMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),

                    // City and Rating Row
                    Row(
                      children: [
                        Icon(
                          Icons.location_city,
                          size: 18,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          city,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.amber.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.amber.shade300),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star,
                                size: 16,
                                color: Colors.amber,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                rating.toString(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.amber,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Description
                    if (description.isNotEmpty) ...[
                      Text(
                        "Description",
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        description,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              _mapController.move(location, 15);
                            },
                            icon: const Icon(Icons.zoom_in_map),
                            label: const Text("Focus on Map"),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.close),
                            label: const Text("Close"),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _toggleSearch() {
    setState(() {
      _isSearchVisible = !_isSearchVisible;
      if (!_isSearchVisible) {
        _searchController.clear();
        _filterSearch('');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios),
          style: IconButton.styleFrom(
            backgroundColor: const Color(
              0xFF42A5F5,
            ), // 👈 Light Blue Background
            foregroundColor: Colors.white, // 👈 White arrow
            shape: const CircleBorder(),
          ),
        ),
        title: Text(
          "City Attractions",
          style: TextStyle(color: Color(0xFF212121)),
        ),

        backgroundColor: Colors.white.withOpacity(0.7),
        elevation: 0,
        actions: [
          AnimatedBuilder(
            animation: _fabAnimation,
            builder: (context, child) => Transform.scale(
              scale: _fabAnimation.value,
              child: IconButton(
                onPressed: _toggleSearch,
                icon: Icon(_isSearchVisible ? Icons.close : Icons.search),
                style: IconButton.styleFrom(backgroundColor: Color(0xFF42A5F5)),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _loading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Loading attractions...",
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            )
          : Stack(
              children: [
                // Map
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: LatLng(24.8607, 67.0011),
                    initialZoom: 6,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                      userAgentPackageName: 'com.example.app',
                    ),
                    MarkerLayer(markers: _markers),
                  ],
                ),

                // Search overlay
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  top: _isSearchVisible
                      ? kToolbarHeight + 16
                      : -200, // 👈 AppBar height
                  left: 16,
                  right: 16,

                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Search field
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: "Search attractions or cities...",
                              prefixIcon: Icon(
                                Icons.search,
                                color: Color(0xFF1565C0),
                              ),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear),
                                      onPressed: () {
                                        _searchController.clear();
                                        _filterSearch('');
                                      },
                                    )
                                  : null,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ),

                        // Search results
                        if (_searchController.text.isNotEmpty &&
                            _filteredAttractions.isNotEmpty)
                          Container(
                            constraints: const BoxConstraints(maxHeight: 300),
                            child: ListView.separated(
                              shrinkWrap: true,
                              padding: const EdgeInsets.only(bottom: 16),
                              itemCount: _filteredAttractions.length,
                              separatorBuilder: (context, index) => Divider(
                                height: 1,
                                color: Colors.grey.shade200,
                              ),
                              itemBuilder: (context, index) {
                                final item = _filteredAttractions[index];
                                return ListTile(
                                  leading: Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      color: Colors.grey.shade100,
                                    ),
                                    child:
                                        item['image'] != null &&
                                            (item['image'] as String).isNotEmpty
                                        ? ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            child: Image.network(
                                              item['image'],
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (
                                                    context,
                                                    error,
                                                    stackTrace,
                                                  ) => Icon(
                                                    Icons.location_city,
                                                    color: Theme.of(
                                                      context,
                                                    ).colorScheme.primary,
                                                  ),
                                            ),
                                          )
                                        : Icon(
                                            Icons.location_city,
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.primary,
                                          ),
                                  ),
                                  title: Text(
                                    item['name'],
                                    style: Theme.of(context).textTheme.bodyLarge
                                        ?.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                  subtitle: Row(
                                    children: [
                                      Icon(
                                        Icons.location_on,
                                        size: 16,
                                        color: Colors.grey.shade600,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(item['city']),
                                      const Spacer(),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.star,
                                            size: 16,
                                            color: Colors.amber,
                                          ),
                                          const SizedBox(width: 2),
                                          Text(item['rating'].toString()),
                                        ],
                                      ),
                                    ],
                                  ),
                                  onTap: () {
                                    _mapController.move(
                                      LatLng(item['lat'], item['lng']),
                                      14,
                                    );
                                    _showAttractionBottomSheet(
                                      item['name'],
                                      item['city'],
                                      item['image'],
                                      item['description'],
                                      item['rating'],
                                      LatLng(item['lat'], item['lng']),
                                    );
                                    _toggleSearch();
                                  },
                                );
                              },
                            ),
                          ),

                        // No results message
                        if (_searchController.text.isNotEmpty &&
                            _filteredAttractions.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.search_off,
                                  size: 48,
                                  color: Colors.grey.shade400,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  "No attractions found",
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: Colors.grey.shade600),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

      // Floating stats card
      floatingActionButton: AnimatedBuilder(
        animation: _fabAnimation,
        builder: (context, child) => Transform.scale(
          scale: _fabAnimation.value,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.location_on, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Text(
                  "${_filteredAttractions.length} attractions",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
