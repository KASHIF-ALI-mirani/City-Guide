// import 'package:cityguide/screens/attractionDetail.dart';
// import 'package:cityguide/screens/cityDetail.dart';
// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';

// class ExploreScreen extends StatefulWidget {
//   const ExploreScreen({Key? key}) : super(key: key);

//   @override
//   State<ExploreScreen> createState() => _ExploreScreenState();
// }

// class _ExploreScreenState extends State<ExploreScreen> {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(body: _buildExploreTab());
//   }

//   Widget _buildExploreTab() {
//     return SingleChildScrollView(
//       padding: const EdgeInsets.only(top: 20, left: 20, right: 20, bottom: 100),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             "Discover Attractions",
//             style: TextStyle(
//               fontSize: 28,
//               fontWeight: FontWeight.w700,
//               letterSpacing: -0.5,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             "Explore amazing places and hidden gems",
//             style: TextStyle(
//               fontSize: 16,
//               color: Colors.grey,
//               fontWeight: FontWeight.w400,
//             ),
//           ),
//           const SizedBox(height: 24),
//           _buildAttractionsList(),
//         ],
//       ),
//     );
//   }

//   // ==================== ATTRACTIONS LIST ==================== //
//   Widget _buildAttractionsList() {
//     return StreamBuilder<QuerySnapshot>(
//       stream: FirebaseFirestore.instance.collection('Attractions').snapshots(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const Center(child: CircularProgressIndicator());
//         }

//         if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//           return _buildNoResults("attractions");
//         }

//         final attractions = snapshot.data!.docs;

//         return ListView.builder(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           itemCount: attractions.length,
//           itemBuilder: (context, index) {
//             final attractionDoc = attractions[index];
//             final attractionData = attractionDoc.data() as Map<String, dynamic>;
//             return _buildAttractionCard(attractionData, attractionDoc.id);
//           },
//         );
//       },
//     );
//   }

//   // ==================== ATTRACTION CARD ==================== //
//   Widget _buildAttractionCard(Map<String, dynamic> attraction, String docId) {
//     final theme = Theme.of(context);
//     final isDark = theme.brightness == Brightness.dark;

//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         color: isDark ? const Color(0xFF1E293B) : Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.08),
//             blurRadius: 20,
//             offset: const Offset(0, 8),
//           ),
//         ],
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           borderRadius: BorderRadius.circular(20),
//           onTap: () {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => AttractionDetail(attractionId: docId),
//               ),
//             );
//           },
//           child: Padding(
//             padding: const EdgeInsets.all(20),
//             child: Row(
//               children: [
//                 Container(
//                   width: 80,
//                   height: 80,
//                   decoration: BoxDecoration(
//                     gradient: const LinearGradient(
//                       colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
//                     ),
//                     borderRadius: BorderRadius.circular(16),
//                   ),
//                   child: ClipRRect(
//                     borderRadius: BorderRadius.circular(16),
//                     child: Image.network(
//                       attraction['image_url'] ?? "",
//                       fit: BoxFit.cover,
//                       errorBuilder: (context, error, stackTrace) {
//                         return const Icon(
//                           Icons.place_rounded,
//                           color: Colors.white,
//                           size: 32,
//                         );
//                       },
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         attraction['name'] ?? "No Name",
//                         style: TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.w700,
//                           color: isDark ? Colors.white : Colors.black87,
//                           letterSpacing: -0.3,
//                         ),
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                       const SizedBox(height: 6),
//                       Text(
//                         attraction['description'] ?? "No description available",
//                         style: TextStyle(
//                           fontSize: 14,
//                           color: isDark ? Colors.grey[400] : Colors.grey[600],
//                           height: 1.4,
//                         ),
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                       const SizedBox(height: 8),
//                       Row(
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 8,
//                               vertical: 4,
//                             ),
//                             decoration: BoxDecoration(
//                               color: const Color(0xFF10B981).withOpacity(0.1),
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                             child: Row(
//                               mainAxisSize: MainAxisSize.min,
//                               children: const [
//                                 Icon(
//                                   Icons.star_rounded,
//                                   size: 12,
//                                   color: Color(0xFF10B981),
//                                 ),
//                                 SizedBox(width: 4),
//                                 Text(
//                                   "4.5",
//                                   style: TextStyle(
//                                     fontSize: 11,
//                                     fontWeight: FontWeight.w600,
//                                     color: Color(0xFF10B981),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           const Spacer(),
//                           Icon(
//                             Icons.arrow_forward_rounded,
//                             size: 18,
//                             color: Colors.grey[500],
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   // ==================== CITY CARD (for later use) ==================== //
//   Widget _buildModernCityCard(Map<String, dynamic> city, String docId) {
//     final theme = Theme.of(context);
//     final isDark = theme.brightness == Brightness.dark;

//     return Container(
//       width: 180,
//       margin: const EdgeInsets.only(right: 20),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           borderRadius: BorderRadius.circular(20),
//           onTap: () {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => CityDetail(cityId: docId),
//               ),
//             );
//           },
//           child: Container(
//             decoration: BoxDecoration(
//               color: isDark ? const Color(0xFF1E293B) : Colors.white,
//               borderRadius: BorderRadius.circular(20),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.08),
//                   blurRadius: 20,
//                   offset: const Offset(0, 8),
//                 ),
//               ],
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 ClipRRect(
//                   borderRadius: const BorderRadius.vertical(
//                     top: Radius.circular(20),
//                   ),
//                   child: Image.network(
//                     city['image_url'] ?? "",
//                     height: 120,
//                     width: double.infinity,
//                     fit: BoxFit.cover,
//                   ),
//                 ),
//                 Expanded(
//                   child: Padding(
//                     padding: const EdgeInsets.all(16),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           city['title'] ?? "No Title",
//                           style: TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.w700,
//                             color: isDark ? Colors.white : Colors.black87,
//                             letterSpacing: -0.3,
//                           ),
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                         const SizedBox(height: 6),
//                         Expanded(
//                           child: Text(
//                             city['description'] ?? "No description available",
//                             style: TextStyle(
//                               fontSize: 13,
//                               color: isDark
//                                   ? Colors.grey[400]
//                                   : Colors.grey[600],
//                               height: 1.4,
//                             ),
//                             maxLines: 3,
//                             overflow: TextOverflow.ellipsis,
//                           ),
//                         ),
//                         const SizedBox(height: 12),
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: const [
//                             Text(
//                               "Popular",
//                               style: TextStyle(
//                                 fontSize: 10,
//                                 fontWeight: FontWeight.w600,
//                                 color: Color(0xFF667EEA),
//                               ),
//                             ),
//                             Icon(
//                               Icons.arrow_forward_rounded,
//                               size: 16,
//                               color: Colors.grey,
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   // ==================== NO RESULT ==================== //
//   Widget _buildNoResults(String type) {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(40),
//         child: Text("No $type found."),
//       ),
//     );
//   }
// }
