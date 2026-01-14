// import 'package:cityguide/screens/dashboard.dart';
// import 'package:cityguide/screens/explore.dart';
// import 'package:cityguide/screens/home.dart';
// import 'package:flutter/material.dart';
// import 'profile.dart';

// class MainLayout extends StatefulWidget {
//   const MainLayout({super.key});

//   @override
//   State<MainLayout> createState() => _MainLayoutState();
// }

// class _MainLayoutState extends State<MainLayout>
//     with SingleTickerProviderStateMixin {
//   int _currentIndex = 0;
//   late AnimationController _navController;
//   late Animation<double> _navAnimation;

//   final List<Widget> _screens = [
//     const Home(),
//     const ExploreScreen(),
//     const ProfileScreen(),
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _navController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 600),
//     );
//     _navAnimation = CurvedAnimation(
//       parent: _navController,
//       curve: Curves.easeOutBack,
//     );

//     // Start animation on load
//     _navController.forward();
//   }

//   @override
//   void dispose() {
//     _navController.dispose();
//     super.dispose();
//   }

//   void _onNavTap(int index) {
//     setState(() => _currentIndex = index);
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final isDark = theme.brightness == Brightness.dark;

//     return Scaffold(
//       body: _screens[_currentIndex],
//       bottomNavigationBar: _buildModernBottomNav(isDark),
//     );
//   }

//   /// Modern Animated Bottom Navigation
//   Widget _buildModernBottomNav(bool isDark) {
//     return AnimatedBuilder(
//       animation: _navAnimation,
//       builder: (context, child) {
//         return Transform.translate(
//           offset: Offset(0, 100 * (1 - _navAnimation.value)),
//           child: Container(
//             margin: const EdgeInsets.all(20),
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 colors: isDark
//                     ? [const Color(0xFF1E293B), const Color(0xFF334155)]
//                     : [Colors.white, Colors.grey[50]!],
//               ),
//               borderRadius: BorderRadius.circular(25),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.1),
//                   blurRadius: 20,
//                   offset: const Offset(0, 10),
//                 ),
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.05),
//                   blurRadius: 40,
//                   offset: const Offset(0, 20),
//                 ),
//               ],
//             ),
//             child: ClipRRect(
//               borderRadius: BorderRadius.circular(25),
//               child: BottomNavigationBar(
//                 currentIndex: _currentIndex,
//                 onTap: _onNavTap,
//                 backgroundColor: Colors.transparent,
//                 elevation: 0,
//                 type: BottomNavigationBarType.fixed,
//                 selectedItemColor: const Color(0xFF667EEA),
//                 unselectedItemColor: isDark
//                     ? Colors.grey[400]
//                     : Colors.grey[600],
//                 selectedLabelStyle: const TextStyle(
//                   fontWeight: FontWeight.w600,
//                   fontSize: 12,
//                 ),
//                 unselectedLabelStyle: const TextStyle(
//                   fontWeight: FontWeight.w500,
//                   fontSize: 11,
//                 ),
//                 items: const [
//                   BottomNavigationBarItem(
//                     icon: Icon(Icons.home_outlined),
//                     activeIcon: Icon(Icons.home_rounded),
//                     label: 'Home',
//                   ),
//                   BottomNavigationBarItem(
//                     icon: Icon(Icons.explore_outlined),
//                     activeIcon: Icon(Icons.explore_rounded),
//                     label: 'Explore',
//                   ),
//                   BottomNavigationBarItem(
//                     icon: Icon(Icons.person_outline_rounded),
//                     activeIcon: Icon(Icons.person_rounded),
//                     label: 'Profile',
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }
