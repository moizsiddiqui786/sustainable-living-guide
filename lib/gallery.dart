import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'home.dart';
import 'aboutus.dart';
import 'contactus.dart';
import 'admindashboard.dart';
import 'login.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  String? userRole;
  bool isLoggedIn = false;
  String selectedDrawerItem = "Image Gallery";

  @override
  void initState() {
    super.initState();
    _loadUserRole();

    FirebaseAuth.instance.authStateChanges().listen((user) {
      setState(() {
        isLoggedIn = user != null;
        if (!isLoggedIn) userRole = null;
      });
      if (isLoggedIn) _loadUserRole();
    });
  }

  void _loadUserRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final snap = await FirebaseFirestore.instance
          .collection('User')
          .where('UserEmail', isEqualTo: user.email)
          .get();

      if (snap.docs.isNotEmpty) {
        setState(() => userRole = snap.docs.first['role']);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // SIMPLE IMAGE LIST (2 per row, multiple lines)
    final List<String> images = [
      'assets/g1.jpg',
      'assets/g2.jpg',
      'assets/g3.png',
      'assets/g4.jpg',
      'assets/g5.png',
      'assets/g6.webp',
      'assets/g7.webp',
      'assets/g8.webp',
      'assets/g9.jpg',
      'assets/g10.webp',
    ];

    return Scaffold(
      drawer: _buildDrawer(context),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E7D32),
        title: const Text(
          'Gallery',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),

      // ----- SIMPLE GRID -----
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: GridView.builder(
          itemCount: images.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, // 2 images per row
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1,
          ),
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SingleImageView(
                      imagePath: images[index],
                    ),
                  ),
                );
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  images[index],
                  fit: BoxFit.cover,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDrawer(context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: Colors.green.shade700),
            child: const Align(
              alignment: Alignment.bottomLeft,
              child: Text(
                'Eco Life App',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          _drawerItem(
            icon: Icons.home,
            title: "Home",
            onTap: () {
              setState(() => selectedDrawerItem = "Home");
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const HomeScreen()),
              );
            },
          ),

          _drawerItem(
            icon: Icons.info_outline,
            title: "About Us",
            onTap: () {
              setState(() => selectedDrawerItem = "About Us");
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutUsPage()),
              );
            },
          ),

          _drawerItem(
            icon: Icons.photo_album,
            title: "Image Gallery",
            onTap: () {
              setState(() => selectedDrawerItem = "Image Gallery");
              Navigator.pop(context);
            },
          ),

          _drawerItem(
            icon: Icons.contact_page,
            title: "Contact Us",
            onTap: () {
              setState(() => selectedDrawerItem = "Contact Us");
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ContactUs()),
              );
            },
          ),

          if (userRole == "admin")
            _drawerItem(
              icon: Icons.admin_panel_settings,
              title: "Admin Dashboard",
              onTap: () {
                setState(() => selectedDrawerItem = "Admin Dashboard");
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminDashboard()),
                );
              },
            ),

          const Divider(),

          isLoggedIn
              ? _drawerItem(
                  icon: Icons.logout,
                  title: "Logout",
                  onTap: () async {
                    await FirebaseAuth.instance.signOut();
                    setState(() {
                      isLoggedIn = false;
                      userRole = null;
                      selectedDrawerItem = "Image Gallery";
                    });

                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const Login()),
                      (route) => false,
                    );
                  },
                )
              : _drawerItem(
                  icon: Icons.person,
                  title: "Login",
                  onTap: () {
                    setState(() => selectedDrawerItem = "Login");
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const Login()),
                    );
                  },
                ),
        ],
      ),
    );
  }

  Widget _drawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    final bool isSelected = selectedDrawerItem == title;

    return ListTile(
      leading: Icon(icon,
          color: isSelected ? Colors.white : Colors.green.shade700),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          color: isSelected ? Colors.white : Colors.black87,
        ),
      ),
      tileColor: isSelected ? Colors.green.shade700 : null,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      onTap: onTap,
    );
  }
}

// -----------------------------------------------------------------------
// ---------------- SIMPLE SINGLE IMAGE VIEW WITH CLOSE BUTTON -----------
// -----------------------------------------------------------------------

class SingleImageView extends StatelessWidget {
  final String imagePath;

  const SingleImageView({super.key, required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: Center(
        child: InteractiveViewer(
          maxScale: 4,
          child: Image.asset(
            imagePath,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
