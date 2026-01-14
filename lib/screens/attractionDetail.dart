import 'dart:async' show Timer;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:cityguide/screens/fullMapScreen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';

class AttractionDetail extends StatefulWidget {
  final String attractionId;
  const AttractionDetail({super.key, required this.attractionId});

  @override
  State<AttractionDetail> createState() => _AttractionDetailState();
}

class _AttractionDetailState extends State<AttractionDetail>
    with SingleTickerProviderStateMixin {
  final TextEditingController _reviewController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<int> _rating = ValueNotifier<int>(5);
  final ValueNotifier<bool> _isScrolled = ValueNotifier<bool>(false);
  final user = FirebaseAuth.instance.currentUser;
  Timer? _scrollTimer;
  int _limit = 5;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Modern Color Scheme
  static const Color primaryColor = Color(0xFF42A5F5);
  static const Color accentColor = Color(0xFFFF6B9D);
  static const Color cardColor = Colors.white;
  static const Color backgroundColor = Color(0xFFF8F9FA);
  static const Color textPrimary = Color(0xFF2D3436);
  static const Color textSecondary = Color(0xFF636E72);
  static const Color successColor = Color(0xFF00B894);
  static const Color warningColor = Color(0xFFFAB62F);
  static const Color errorColor = Color(0xFFE17055);
  List<QueryDocumentSnapshot>? _cachedReviews;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _setupScrollListener();
    _setupAnimation();
    _loadInitialReviews();
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      if (_scrollTimer?.isActive ?? false) _scrollTimer?.cancel();
      _scrollTimer = Timer(const Duration(milliseconds: 100), () {
        _isScrolled.value = _scrollController.offset > 200;
      });
    });
  }

  void _setupAnimation() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  Future<void> _loadInitialReviews() async {
    final reviews = await FirebaseFirestore.instance
        .collection("Attractions")
        .doc(widget.attractionId)
        .collection("reviews")
        .orderBy("createdAt", descending: true)
        .limit(_limit)
        .get();

    setState(() {
      _cachedReviews = reviews.docs;
    });
  }

  Future<void> _loadMoreReviews() async {
    if (_isLoadingMore || _cachedReviews == null || _cachedReviews!.isEmpty) {
      return;
    }

    setState(() => _isLoadingMore = true);

    final lastDocument = _cachedReviews!.last;
    final moreReviews = await FirebaseFirestore.instance
        .collection("Attractions")
        .doc(widget.attractionId)
        .collection("reviews")
        .orderBy("createdAt", descending: true)
        .startAfterDocument(lastDocument)
        .limit(5)
        .get();

    setState(() {
      _cachedReviews!.addAll(moreReviews.docs);
      _isLoadingMore = false;
      _limit += 5;
    });
  }

  @override
  void dispose() {
    _scrollTimer?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _animationController.dispose();
    _reviewController.dispose();
    _rating.dispose();
    _isScrolled.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollTimer?.isActive ?? false) _scrollTimer?.cancel();
    _scrollTimer = Timer(const Duration(milliseconds: 100), () {
      _isScrolled.value = _scrollController.offset > 200;
    });
  }

  Future<void> _openMap(double lat, double lng) async {
    final Uri url = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=$lat,$lng",
    );
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw "Could not open Google Maps.";
    }
  }

  Future<void> _addReview(
    String attractionId,
    String reviewText,
    int rating,
  ) async {
    if (user == null) {
      _showLoginDialog();
      return;
    }
    print("DEBUG: attractionId = $attractionId");
    print("DEBUG: reviewText = $reviewText");
    print("DEBUG: rating = $rating");

    if (reviewText.trim().isEmpty) {
      _showSnackBar("Please write a review", errorColor);
      return;
    }

    try {
      final userDoc = await FirebaseFirestore.instance
          .collection("Users")
          .doc(user!.uid)
          .get();

      final userName = userDoc.exists && userDoc.data()?["name"] != null
          ? userDoc.data()!["name"]
          : "Anonymous User";

      await FirebaseFirestore.instance
          .collection("Attractions")
          .doc(attractionId)
          .collection("reviews")
          .add({
            "userId": user!.uid,
            "attractionId": attractionId,
            "userName": userName,
            "reviewText": reviewText,
            "rating": rating,
            "createdAt": FieldValue.serverTimestamp(),
            "likedBy": [],
            "dislikedBy": [],
          });

      _reviewController.clear();
      _rating.value = 5; // Update the ValueNotifier instead of using setState
      _showSnackBar("Review added successfully! ✨", successColor);
      HapticFeedback.lightImpact();

      // Optionally refresh the reviews list
      await _loadInitialReviews();
    } catch (e) {
      _showSnackBar("Failed to add review. Try again.", errorColor);
    }
  }

  Future<void> _toggleLike(String reviewId) async {
    if (user == null) return;

    HapticFeedback.lightImpact();
    final ref = FirebaseFirestore.instance
        .collection("Attractions")
        .doc(widget.attractionId)
        .collection("reviews")
        .doc(reviewId);

    final doc = await ref.get();
    if (!doc.exists) return;

    List likedBy = List.from(doc['likedBy'] ?? []);

    if (likedBy.contains(user!.uid)) {
      // Agar already like hai → hatao
      await ref.update({
        "likedBy": FieldValue.arrayRemove([user!.uid]),
      });
    } else {
      // Agar like nahi hai → add karo aur dislike hatao
      await ref.update({
        "likedBy": FieldValue.arrayUnion([user!.uid]),
        "dislikedBy": FieldValue.arrayRemove([user!.uid]),
      });
    }
  }

  Future<void> _toggleDislike(String reviewId) async {
    if (user == null) return;

    HapticFeedback.lightImpact();
    final ref = FirebaseFirestore.instance
        .collection("Attractions")
        .doc(widget.attractionId)
        .collection("reviews")
        .doc(reviewId);

    final doc = await ref.get();
    if (!doc.exists) return;

    List dislikedBy = List.from(doc['dislikedBy'] ?? []);

    if (dislikedBy.contains(user!.uid)) {
      // Agar already dislike hai → hatao
      await ref.update({
        "dislikedBy": FieldValue.arrayRemove([user!.uid]),
      });
    } else {
      // Agar dislike nahi hai → add karo aur like hatao
      await ref.update({
        "dislikedBy": FieldValue.arrayUnion([user!.uid]),
        "likedBy": FieldValue.arrayRemove([user!.uid]),
      });
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showLoginDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Login Required"),
        content: const Text("Please log in to write a review."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Add navigation to login screen
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text("Login"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection("Attractions")
            .doc(widget.attractionId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
              ),
            );
          }

          var data = snapshot.data!.data() as Map<String, dynamic>;
          return _buildContent(data);
        },
      ),
    );
  }

  Widget _buildContent(Map<String, dynamic> data) {
    String name = data['name'] ?? "No Name";
    String description = data['description'] ?? "No Description";
    String image = data['image'] ?? "";
    String contact = data['contactInfo'] ?? "N/A";
    String openingHours = data['hours'] ?? "N/A";

    GeoPoint location = data['location'];
    double latitude = location.latitude;
    double longitude = location.longitude;

    return CustomScrollView(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      slivers: [
        _buildModernSliverAppBar(name, image, widget.attractionId),
        SliverToBoxAdapter(
          child: Column(
            children: [
              _buildAttractionInfo(name, description),
              _buildContactInfo(contact, openingHours),
              RepaintBoundary(child: _buildMapSection(latitude, longitude)),
              _buildActionButtons(latitude, longitude),
              _buildReviewForm(),
              _buildReviewsList(),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildModernSliverAppBar(
    String name,
    String image,
    String attractionId,
  ) {
    return ValueListenableBuilder<bool>(
      valueListenable: _isScrolled,
      builder: (context, isScrolled, _) {
        return SliverAppBar(
          expandedHeight: 300,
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
          title: isScrolled
              ? Text(
                  name,
                  style: const TextStyle(
                    color: textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                )
              : null,
          leading: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isScrolled ? primaryColor : Colors.black26,
              borderRadius: BorderRadius.circular(100),
            ),
            child: IconButton(
              icon: Icon(
                Icons.arrow_back,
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
                borderRadius: BorderRadius.circular(50),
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
            stretchModes: const [
              StretchMode.zoomBackground,
              StretchMode.blurBackground,
            ],
            background: Stack(
              fit: StackFit.expand,
              children: [
                // Hero Image
                Hero(
                  tag: 'attraction_$attractionId',
                  child: image.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: image,
                          fit: BoxFit.cover,
                          placeholder: (context, url) =>
                              _buildGradientBackground(),
                          errorWidget: (context, url, error) =>
                              _buildGradientBackground(),
                        )
                      : _buildGradientBackground(),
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
                // Attraction info (only when not scrolled)
                if (!isScrolled)
                  Positioned(
                    bottom: 80,
                    left: 24,
                    right: 24,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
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
                                "Explore more here", // yahan tum city/country dal sakte ho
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

  Widget _buildGradientBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryColor, accentColor],
        ),
      ),
      child: const Center(
        child: Icon(Icons.place, size: 80, color: Colors.white),
      ),
    );
  }

  Widget _buildAttractionInfo(String name, String description) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: textPrimary,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              "About",
              style: TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            description,
            style: const TextStyle(
              fontSize: 16,
              height: 1.6,
              color: textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactInfo(String contact, String openingHours) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: _buildInfoCard(
              Icons.phone,
              "Contact",
              contact,
              successColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildInfoCard(
              Icons.access_time,
              "Hours",
              openingHours,
              warningColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
    IconData icon,
    String title,
    String value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: textPrimary,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapSection(double latitude, double longitude) {
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.location_on, color: primaryColor),
                ),
                const SizedBox(width: 12),
                const Text(
                  "Location",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 200,
            margin: const EdgeInsets.symmetric(horizontal: 20),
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
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: LatLng(latitude, longitude),
                  initialZoom: 14,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.cityguide',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        width: 80,
                        height: 80,
                        point: LatLng(latitude, longitude),
                        child: const Icon(
                          Icons.location_on,
                          color: primaryColor,
                          size: 40,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildActionButtons(double latitude, double longitude) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                HapticFeedback.lightImpact();
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) =>
                        FullMapScreen(lat: latitude, lng: longitude),
                    transitionsBuilder:
                        (context, animation, secondaryAnimation, child) {
                          return FadeTransition(
                            opacity: animation,
                            child: child,
                          );
                        },
                  ),
                );
              },
              icon: const Icon(Icons.fullscreen, color: Colors.white),
              label: const Text(
                "Full Map",
                style: TextStyle(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                HapticFeedback.lightImpact();
                _openMap(latitude, longitude);
              },
              icon: const Icon(Icons.directions, color: Colors.white),
              label: const Text(
                "Directions",
                style: TextStyle(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: successColor,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewForm() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.rate_review, color: accentColor),
              ),
              const SizedBox(width: 12),
              const Text(
                "Write a Review",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            "Rating",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          ValueListenableBuilder<int>(
            valueListenable: _rating,
            builder: (context, ratingValue, child) {
              return Row(
                children: List.generate(5, (index) {
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      _rating.value = index + 1;
                    },
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        Icons.star,
                        size: 32,
                        color: index < ratingValue
                            ? warningColor
                            : Colors.grey.shade300,
                      ),
                    ),
                  );
                }),
              );
            },
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _reviewController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: "Share your experience...",
              hintStyle: TextStyle(color: Colors.grey.shade500),
              filled: true,
              fillColor: backgroundColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: primaryColor, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                _addReview(
                  widget.attractionId,
                  _reviewController.text.trim(),
                  _rating.value, // Use .value to get the current rating
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: const Text(
                "Submit Review",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewsList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("Attractions")
          .doc(widget.attractionId)
          .collection("reviews")
          .orderBy("createdAt", descending: true)
          .limit(_limit) // 🔹 limit maintain raha
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyReviews();
        }

        var reviews = snapshot.data!.docs;

        return Column(
          children: [
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: reviews.length,
              itemBuilder: (context, index) {
                return _buildReviewCard(reviews[index]);
              },
            ),
            if (reviews.length >= _limit) _buildLoadMoreButton(),
          ],
        );
      },
    );
  }

  Widget _buildEmptyReviews() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.rate_review_outlined,
            size: 48,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            "No reviews yet",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Be the first to share your experience!",
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(QueryDocumentSnapshot review) {
    var reviewData = review.data() as Map<String, dynamic>;
    String userName = reviewData['userName'] ?? "Anonymous";
    String formattedDate = "";
    if (reviewData['createdAt'] != null) {
      final timestamp = reviewData['createdAt'] as Timestamp;
      formattedDate = DateFormat('dd MMM yyyy').format(timestamp.toDate());
    }
    String reviewText = reviewData['reviewText'] ?? "";
    int rating = reviewData['rating'] ?? 0;
    List likedBy = List.from(reviewData['likedBy'] ?? []);
    List dislikedBy = List.from(reviewData['dislikedBy'] ?? []);
    bool isLiked = user != null && likedBy.contains(user!.uid);
    bool isDisliked = user != null && dislikedBy.contains(user!.uid);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: primaryColor.withOpacity(0.1),
                child: Text(
                  userName[0].toUpperCase(),
                  style: const TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: textPrimary,
                        fontSize: 16,
                      ),
                    ),
                    if (formattedDate.isNotEmpty)
                      Text(
                        formattedDate,
                        style: const TextStyle(
                          fontSize: 12,
                          color: textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: warningColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, color: warningColor, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      rating.toString(),
                      style: const TextStyle(
                        color: warningColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            reviewText,
            style: const TextStyle(
              fontSize: 15,
              height: 1.5,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildReactionButton(
                icon: isLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
                count: likedBy.length,
                isActive: isLiked,
                color: successColor,
                onTap: () => _toggleLike(review.id),
              ),
              const SizedBox(width: 16),
              _buildReactionButton(
                icon: isDisliked ? Icons.thumb_down : Icons.thumb_down_outlined,
                count: dislikedBy.length,
                isActive: isDisliked,
                color: errorColor,
                onTap: () => _toggleDislike(review.id),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReactionButton({
    required IconData icon,
    required int count,
    required bool isActive,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? color.withOpacity(0.1) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? color : Colors.grey.shade300,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isActive ? color : Colors.grey.shade600,
            ),
            if (count > 0) ...[
              const SizedBox(width: 4),
              Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isActive ? color : Colors.grey.shade600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLoadMoreButton() {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      width: double.infinity,
      child: OutlinedButton(
        onPressed: _isLoadingMore ? null : _loadMoreReviews,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          side: const BorderSide(color: primaryColor),
        ),
        child: _isLoadingMore
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                ),
              )
            : const Text(
                "Load More Reviews",
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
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
}
