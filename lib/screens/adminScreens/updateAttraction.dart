import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';

class UpdateAttraction extends StatefulWidget {
  final String docId;
  final Map<String, dynamic> attractionData;

  const UpdateAttraction({
    super.key,
    required this.docId,
    required this.attractionData,
  });

  @override
  State<UpdateAttraction> createState() => _UpdateAttractionState();
}

class _UpdateAttractionState extends State<UpdateAttraction>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  late TextEditingController nameController;
  late TextEditingController categoryController;
  late TextEditingController descriptionController;
  late TextEditingController contactController;
  late TextEditingController imageController;
  late TextEditingController hoursController;
  late TextEditingController ratingController;
  late TextEditingController latitudeController;
  late TextEditingController longitudeController;

  String? selectedCityId;
  Map<String, String> cityMap = {}; // cityId -> cityName

  bool _isLoading = false;
  String? _imagePreview;

  @override
  void initState() {
    super.initState();

    // Animations
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutBack,
          ),
        );
    _animationController.forward();

    // Controllers
    nameController = TextEditingController(text: widget.attractionData['name']);
    categoryController = TextEditingController(
      text: widget.attractionData['category'],
    );
    descriptionController = TextEditingController(
      text: widget.attractionData['description'],
    );
    contactController = TextEditingController(
      text: widget.attractionData['contactInfo'],
    );
    imageController = TextEditingController(
      text: widget.attractionData['image'],
    );
    hoursController = TextEditingController(
      text: widget.attractionData['hours'] ?? '',
    );
    ratingController = TextEditingController(
      text: widget.attractionData['rating']?.toString() ?? '',
    );

    if (widget.attractionData['location'] is GeoPoint) {
      GeoPoint loc = widget.attractionData['location'];
      latitudeController = TextEditingController(text: loc.latitude.toString());
      longitudeController = TextEditingController(
        text: loc.longitude.toString(),
      );
    } else {
      latitudeController = TextEditingController();
      longitudeController = TextEditingController();
    }

    selectedCityId = widget.attractionData['cityId'];
    _imagePreview = widget.attractionData['image'];

    fetchCities();
  }

  @override
  void dispose() {
    _animationController.dispose();
    nameController.dispose();
    categoryController.dispose();
    descriptionController.dispose();
    contactController.dispose();
    imageController.dispose();
    hoursController.dispose();
    ratingController.dispose();
    latitudeController.dispose();
    longitudeController.dispose();
    super.dispose();
  }

  void fetchCities() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('Cities')
        .get();
    setState(() {
      for (var doc in snapshot.docs) {
        cityMap[doc.id] = doc['title'] ?? 'Unknown';
      }
    });
  }

  void _onImageUrlChanged() {
    setState(() {
      _imagePreview = imageController.text.trim().isNotEmpty
          ? imageController.text.trim()
          : null;
    });
  }

  Future<void> updateAttraction() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      double lat = double.tryParse(latitudeController.text) ?? 0;
      double lng = double.tryParse(longitudeController.text) ?? 0;

      await FirebaseFirestore.instance
          .collection('Attractions')
          .doc(widget.docId)
          .update({
            'name': nameController.text.trim(),
            'category': categoryController.text.trim(),
            'description': descriptionController.text.trim(),
            'contactInfo': contactController.text.trim(),
            'image': imageController.text.trim(),
            'hours': hoursController.text.trim(),
            'rating': double.tryParse(ratingController.text) ?? 0,
            'location': GeoPoint(lat, lng),
            'cityId': selectedCityId,
          });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Text(
                  "Attraction updated successfully!",
                  style: GoogleFonts.inter(color: Colors.white),
                ),
              ],
            ),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Failed to update attraction: $e",
              style: GoogleFonts.inter(color: Colors.white),
            ),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          "Update Attraction",
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            color: const Color(0xFF424242),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Color(0xFF42A5F5)),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : updateAttraction,
            child: _isLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF42A5F5),
                    ),
                  )
                : Text(
                    "Save",
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF42A5F5),
                    ),
                  ),
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _buildHeader(),
                  const SizedBox(height: 20),
                  if (_imagePreview != null) _buildImagePreview(),
                  _buildTextField(
                    "Name",
                    "Enter attraction name",
                    Icons.place,
                    nameController,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    "Category",
                    "Enter category",
                    Icons.category,
                    categoryController,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    "Description",
                    "Enter description",
                    Icons.description,
                    descriptionController,
                    maxLines: 4,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    "Contact Info",
                    "Enter contact",
                    Icons.phone,
                    contactController,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    "Image URL",
                    "Enter image url",
                    Icons.image,
                    imageController,
                    onChanged: (_) => _onImageUrlChanged(),
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    "Hours",
                    "Opening hours",
                    Icons.access_time,
                    hoursController,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          "Latitude",
                          "Enter latitude",
                          Icons.map,
                          latitudeController,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextField(
                          "Longitude",
                          "Enter longitude",
                          Icons.map_outlined,
                          longitudeController,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    "Rating",
                    "Enter rating",
                    Icons.star,
                    ratingController,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: selectedCityId,
                    items: cityMap.entries
                        .map(
                          (e) => DropdownMenuItem(
                            value: e.key,
                            child: Text(e.value),
                          ),
                        )
                        .toList(),
                    onChanged: (val) => setState(() => selectedCityId = val),
                    decoration: InputDecoration(
                      labelText: "City",
                      fillColor: Colors.grey.shade50,
                      filled: true,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.grey.shade300,
                          width: 1.5,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.grey.shade500,
                          width: 2,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  _buildUpdateButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF42A5F5), Color(0xFF1565C0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.edit_location_alt, color: Colors.white, size: 32),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Update Attraction",
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "Modify details of this attraction",
                style: GoogleFonts.inter(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      height: 200,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.network(
          _imagePreview!,
          fit: BoxFit.cover,
          errorBuilder: (ctx, err, stack) => Center(
            child: Icon(Icons.broken_image, color: Colors.grey, size: 40),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    String hint,
    IconData icon,
    TextEditingController controller, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF424242),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          validator: (val) => val!.isEmpty ? "Please enter $label" : null,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: const Color(0xFF42A5F5)),
            filled: true,
            fillColor: Colors.grey.shade50,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.grey.shade300,
                width: 1.5,
              ), // light grey border
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.grey.shade500,
                width: 2,
              ), // darker grey when focused
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.red,
                width: 1.5,
              ), // red when error
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.redAccent, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUpdateButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _isLoading ? null : updateAttraction,
        icon: const Icon(Icons.update),
        label: _isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Text("Update Attraction"),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF42A5F5),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
