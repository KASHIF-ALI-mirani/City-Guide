// Core Flutter imports
import 'dart:async';

// External package imports
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Internal app imports
import 'package:cityguide/screens/attractionDetail.dart';

class CityDetail extends StatefulWidget {
  final String cityId;
  const CityDetail({super.key, required this.cityId});

  @override
  State<CityDetail> createState() => _CityDetailPageState();
}

class _CityDetailPageState extends State<CityDetail> {
  // Controllers & Notifiers
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _isScrolled = ValueNotifier<bool>(false);
  final ValueNotifier<Map<String, dynamic>?> _cityData =
      ValueNotifier<Map<String, dynamic>?>(null);
  Timer? _scrollTimer;

  // Cache for attractions
  List<QueryDocumentSnapshot>? _cachedAttractions;
  bool _isLoadingAttractions = true;
  String? _attractionsError;

  // Constants
  static const double _kAppBarExpandedHeight = 300.0;
  static const double _kScrollThreshold = 200.0;
  static const Duration _kScrollDebounceTime = Duration(milliseconds: 100);
  static const Duration _kTransitionDuration = Duration(milliseconds: 300);

  // Colors
  static const Color primaryColor = Color(0xFF42A5F5);
  static const Color accentColor = Color(0xFFFF6B9D);
  static const Color backgroundColor = Color(0xFFF8F9FA);
  static const Color cardColor = Colors.white;
  static const Color textPrimary = Color(0xFF2D3436);
  static const Color textSecondary = Color(0xFF636E72);

  @override
  void initState() {
    super.initState();
    debugPrint("🟢 CityDetail opened with cityId: ${widget.cityId}");
    _setupScrollListener();
    _loadCity();
    _loadAttractions();
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      if (_scrollTimer?.isActive ?? false) _scrollTimer?.cancel();
      _scrollTimer = Timer(_kScrollDebounceTime, () {
        _isScrolled.value = _scrollController.offset > _kScrollThreshold;
      });
    });
  }

  Future<void> _loadCity() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('Cities')
          .doc(widget.cityId)
          .get();

      if (snapshot.exists) {
        _cityData.value = snapshot.data();
      } else {
        debugPrint("⚠️ City not found");
      }
    } catch (e) {
      debugPrint("⚠️ Error loading city: $e");
    }
  }

  Future<void> _loadAttractions() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('Attractions')
          .where('cityId', isEqualTo: widget.cityId)
          .get();

      setState(() {
        _cachedAttractions = snapshot.docs;
        _isLoadingAttractions = false;
      });
    } catch (e) {
      setState(() {
        _attractionsError = e.toString();
        _isLoadingAttractions = false;
      });
    }
  }

  @override
  void dispose() {
    _scrollTimer?.cancel();
    _scrollController.dispose();
    _isScrolled.dispose();
    _cityData.dispose();
    super.dispose();
  }

  void _showComingSoon(String feature) {
    HapticFeedback.lightImpact();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          feature,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text("Coming soon! Stay tuned for updates."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text("Got it"),
          ),
        ],
      ),
    );
  }

  Widget _buildGradientBackground() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.blue.shade300, Colors.purple.shade300],
        ),
      ),
      child: Icon(
        Icons.location_city,
        size: 80,
        color: Colors.white.withOpacity(0.5),
      ),
    );
  }

  Widget _buildEmptyAttractionsContainer() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(Icons.explore_off, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            "No attractions yet",
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Check back soon for new attractions!",
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorContainer(String errorMessage) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade600),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              errorMessage,
              style: TextStyle(color: Colors.red.shade700, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Map<String, dynamic>?>(
      valueListenable: _cityData,
      builder: (context, cityData, _) {
        if (cityData == null) {
          return Scaffold(
            backgroundColor: backgroundColor,
            body: const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: backgroundColor,
          body: _buildContent(cityData),
        );
      },
    );
  }

  Widget _buildContent(Map<String, dynamic> city) {
    return CustomScrollView(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      slivers: [
        _buildModernSliverAppBar(city),
        _buildCityInfo(city),
        _buildAttractionsHeader(),
        _buildAttractionsList(),
        const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
      ],
    );
  }

  Widget _buildModernSliverAppBar(Map<String, dynamic> city) {
    return ValueListenableBuilder<bool>(
      valueListenable: _isScrolled,
      builder: (context, isScrolled, _) {
        return SliverAppBar(
          expandedHeight: _kAppBarExpandedHeight,
          pinned: true,
          stretch: true,
          backgroundColor: isScrolled ? cardColor : Colors.transparent,
          foregroundColor: isScrolled ? textPrimary : Colors.white,
          elevation: isScrolled ? 8 : 0,
          shadowColor: Colors.black26,
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarIconBrightness: isScrolled
                ? Brightness.dark
                : Brightness.light,
            statusBarColor: Colors.transparent,
          ),
          leading: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isScrolled ? primaryColor : Colors.black26,
              borderRadius: BorderRadius.circular(50),
            ),
            child: IconButton(
              icon: Icon(
                Icons.arrow_back_ios,
                color: isScrolled ? Colors.white : Colors.white,
                size: 20,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          actions: [
            Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isScrolled ? primaryColor : Colors.black26,
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: Icon(
                  Icons.favorite_border,
                  color: isScrolled ? Colors.white : Colors.white,
                  size: 20,
                ),
                onPressed: () => _showComingSoon("Favorites"),
              ),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            title: isScrolled
                ? Text(
                    city['title'] ?? 'City',
                    style: const TextStyle(
                      color: textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  )
                : null,
            stretchModes: const [
              StretchMode.zoomBackground,
              StretchMode.blurBackground,
            ],
            background: Stack(
              fit: StackFit.expand,
              children: [
                // Cached Image with Hero animation
                Hero(
                  tag: 'city_${city['id'] ?? widget.cityId}',
                  child: CachedNetworkImage(
                    imageUrl: city['image_url'] ?? '',
                    fit: BoxFit.cover,
                    placeholder: (context, url) => _buildGradientBackground(),
                    errorWidget: (context, url, error) =>
                        _buildGradientBackground(),
                  ),
                ),
                // Gradient Overlay
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.1),
                        Colors.black.withOpacity(0.3),
                      ],
                    ),
                  ),
                ),
                // City Information
                if (!isScrolled)
                  Positioned(
                    bottom: 80,
                    left: 24,
                    right: 24,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          city['title'] ?? 'Unknown City',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(
                                offset: Offset(0, 2),
                                blurRadius: 8,
                                color: Colors.black45,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              color: Colors.white.withOpacity(0.9),
                              size: 18,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                city['country'] ?? 'Explore',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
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
        );
      },
    );
  }

  Widget _buildCityInfo(Map<String, dynamic> city) {
    return SliverToBoxAdapter(
      child: Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                "About",
                style: TextStyle(
                  color: Colors.blue.shade700,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              city['description'] ?? 'No description available.',
              style: const TextStyle(
                fontSize: 16,
                height: 1.6,
                color: textSecondary,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttractionsHeader() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        child: Row(
          children: [
            const Text(
              "Top Attractions",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: () => _showComingSoon("View All"),
              style: TextButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                "View All",
                style: TextStyle(
                  color: Colors.blue.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttractionsList() {
    if (_isLoadingAttractions) {
      return const SliverToBoxAdapter(
        child: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
          ),
        ),
      );
    }

    if (_attractionsError != null) {
      return SliverToBoxAdapter(
        child: _buildErrorContainer(_attractionsError!),
      );
    }

    if (_cachedAttractions?.isEmpty ?? true) {
      return SliverToBoxAdapter(child: _buildEmptyAttractionsContainer());
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          final doc = _cachedAttractions![index];
          final attraction = doc.data() as Map<String, dynamic>;
          return _buildModernAttractionCard(attraction, doc.id, index);
        }, childCount: _cachedAttractions!.length),
      ),
    );
  }

  Widget _buildModernAttractionCard(
    Map<String, dynamic> attraction,
    String docId,
    int index,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        elevation: 0,
        shadowColor: Colors.black12,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: InkWell(
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) =>
                      AttractionDetail(attractionId: docId),
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) {
                        return SlideTransition(
                          position: animation.drive(
                            Tween(
                              begin: const Offset(1.0, 0.0),
                              end: Offset.zero,
                            ).chain(CurveTween(curve: Curves.easeInOutCubic)),
                          ),
                          child: child,
                        );
                      },
                  transitionDuration: _kTransitionDuration,
                ),
              );
            },
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Hero(
                    tag: 'attraction_$docId',
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: CachedNetworkImage(
                          imageUrl: attraction['image'] ?? '',
                          fit: BoxFit.cover,
                          placeholder: (context, url) =>
                              _buildGradientBackground(),
                          errorWidget: (context, url, error) =>
                              _buildGradientBackground(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          attraction['name'] ?? 'Unknown',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            attraction['category'] ?? 'General',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.blue.shade700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.star,
                              size: 16,
                              color: Color(0xFF00B894),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              "4.5",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "• Popular",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Colors.blue.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
