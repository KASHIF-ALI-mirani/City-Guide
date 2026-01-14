// import 'package:cityguide/screens/updateProfile.dart';
// import 'package:flutter/material.dart';

// class ProfileScreen extends StatefulWidget {
//   const ProfileScreen({super.key});

//   @override
//   State<ProfileScreen> createState() => _ProfileScreenState();
// }

// class _ProfileScreenState extends State<ProfileScreen> {
//   // Dummy user data (Firebase se laa sakte ho)
//   final currentUser = {
//     "displayName": "Uzair Hashmi",
//     "email": "uzair@example.com",
//   };

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final isDark = theme.brightness == Brightness.dark;

//     return Scaffold(
//       backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.grey[100],
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(20),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               _buildProfileHeader(isDark),
//               const SizedBox(height: 24),
//               _buildProfileStats(isDark),
//               const SizedBox(height: 24),
//               _buildProfileOptions(isDark),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildProfileTab() {
//     final theme = Theme.of(context);
//     final isDark = theme.brightness == Brightness.dark;

//     return SingleChildScrollView(
//       padding: const EdgeInsets.only(top: 20, left: 20, right: 20, bottom: 100),
//       child: Column(
//         children: [
//           const SizedBox(height: 20),
//           _buildProfileHeader(isDark),
//           const SizedBox(height: 32),
//           _buildProfileStats(isDark),
//           const SizedBox(height: 24),
//           _buildProfileOptions(isDark),
//         ],
//       ),
//     );
//   }

//   /// 🔹 Profile Header
//   Widget _buildProfileHeader(bool isDark) {
//     return Column(
//       children: [
//         Stack(
//           children: [
//             Container(
//               width: 120,
//               height: 120,
//               decoration: BoxDecoration(
//                 gradient: const LinearGradient(
//                   colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
//                 ),
//                 borderRadius: BorderRadius.circular(30),
//                 boxShadow: [
//                   BoxShadow(
//                     color: const Color(0xFF667EEA).withOpacity(0.3),
//                     blurRadius: 20,
//                     offset: const Offset(0, 10),
//                   ),
//                 ],
//               ),
//               child: Center(
//                 child: Text(
//                   currentUser["displayName"]!.substring(0, 1).toUpperCase(),
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 48,
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//               ),
//             ),
//             Positioned(
//               bottom: 0,
//               right: 0,
//               child: Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF10B981),
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: Colors.white, width: 3),
//                 ),
//                 child: const Icon(
//                   Icons.verified_rounded,
//                   color: Colors.white,
//                   size: 16,
//                 ),
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 20),
//         Text(
//           currentUser["displayName"] ?? "Explorer",
//           style: const TextStyle(
//             fontSize: 28,
//             fontWeight: FontWeight.w700,
//             letterSpacing: -0.5,
//           ),
//         ),
//         const SizedBox(height: 6),
//         Text(
//           currentUser["email"] ?? "explorer@example.com",
//           style: TextStyle(
//             fontSize: 16,
//             color: isDark ? Colors.grey[400] : Colors.grey[600],
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//       ],
//     );
//   }

//   /// 🔹 Stats Section
//   Widget _buildProfileStats(bool isDark) {
//     return Container(
//       padding: const EdgeInsets.all(24),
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
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceAround,
//         children: [
//           _buildStatItem(
//             "Places Visited",
//             "12",
//             Icons.place_rounded,
//             const Color(0xFF667EEA),
//           ),
//           _buildStatItem(
//             "Favorites",
//             "8",
//             Icons.favorite_rounded,
//             const Color(0xFFEF4444),
//           ),
//           _buildStatItem(
//             "Reviews",
//             "24",
//             Icons.rate_review_rounded,
//             const Color(0xFF10B981),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildStatItem(
//     String label,
//     String value,
//     IconData icon,
//     Color color,
//   ) {
//     return Column(
//       children: [
//         Container(
//           padding: const EdgeInsets.all(16),
//           decoration: BoxDecoration(
//             color: color.withOpacity(0.1),
//             borderRadius: BorderRadius.circular(16),
//           ),
//           child: Icon(icon, color: color, size: 24),
//         ),
//         const SizedBox(height: 12),
//         Text(
//           value,
//           style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
//         ),
//         const SizedBox(height: 4),
//         Text(
//           label,
//           style: TextStyle(
//             fontSize: 12,
//             color: Colors.grey[600],
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//       ],
//     );
//   }

//   /// 🔹 Profile Options
//   Widget _buildProfileOptions(bool isDark) {
//     return Column(
//       children: [
//         _buildProfileOption(
//           icon: Icons.person_outline_rounded,
//           title: "Edit Profile",
//           subtitle: "Update your personal information",
//           color: const Color(0xFF667EEA),
//           onTap: () {
//             Navigator.push(
//               context,
//               MaterialPageRoute(builder: (context) => const UpdateProfile()),
//             );
//           },
//         ),
//         _buildProfileOption(
//           icon: Icons.notifications_rounded,
//           title: "Notifications",
//           subtitle: "Manage your notification preferences",
//           color: const Color(0xFF10B981),
//           onTap: () => _showComingSoon("Notifications Settings"),
//         ),
//         _buildProfileOption(
//           icon: Icons.security_rounded,
//           title: "Privacy & Security",
//           subtitle: "Manage your account security",
//           color: const Color(0xFFF59E0B),
//           onTap: () => _showComingSoon("Privacy Settings"),
//         ),
//         _buildProfileOption(
//           icon: Icons.help_outline_rounded,
//           title: "Help & Support",
//           subtitle: "Get help and contact support",
//           color: const Color(0xFF8B5CF6),
//           onTap: () => _showComingSoon("Help Center"),
//         ),
//         const SizedBox(height: 12),
//         _buildProfileOption(
//           icon: Icons.logout_rounded,
//           title: "Sign Out",
//           subtitle: "Sign out from your account",
//           color: const Color(0xFFEF4444),
//           onTap: _handleLogout,
//           isDestructive: true,
//         ),
//       ],
//     );
//   }

//   Widget _buildProfileOption({
//     required IconData icon,
//     required String title,
//     required String subtitle,
//     required Color color,
//     required VoidCallback onTap,
//     bool isDestructive = false,
//   }) {
//     final theme = Theme.of(context);
//     final isDark = theme.brightness == Brightness.dark;

//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       decoration: BoxDecoration(
//         color: isDark ? const Color(0xFF1E293B) : Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 15,
//             offset: const Offset(0, 5),
//           ),
//         ],
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           borderRadius: BorderRadius.circular(16),
//           onTap: onTap,
//           child: Padding(
//             padding: const EdgeInsets.all(20),
//             child: Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: color.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Icon(icon, color: color, size: 20),
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         title,
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w600,
//                           color: isDestructive ? color : null,
//                         ),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         subtitle,
//                         style: TextStyle(fontSize: 14, color: Colors.grey[600]),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Icon(
//                   Icons.arrow_forward_ios_rounded,
//                   size: 16,
//                   color: Colors.grey[400],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   /// Helpers
//   void _showComingSoon(String feature) {
//     ScaffoldMessenger.of(
//       context,
//     ).showSnackBar(SnackBar(content: Text("$feature coming soon 🚀")));
//   }

//   void _handleLogout() {
//     ScaffoldMessenger.of(
//       context,
//     ).showSnackBar(const SnackBar(content: Text("Logged out successfully ✅")));
//   }
// }
