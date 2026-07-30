import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'contactus.dart';
import 'gallery.dart';
import 'admindashboard.dart';
import 'login.dart';
import 'home.dart';

class AboutUsPage extends StatefulWidget {
  const AboutUsPage({super.key});

  @override
  State<AboutUsPage> createState() => _AboutUsPageState();
}

class _AboutUsPageState extends State<AboutUsPage> {
  String? userRole;
  bool isLoggedIn = false;
  String selectedDrawerItem = "About Us";

  @override
  void initState() {
    super.initState();
    _loadUserRole();
  }

  void _loadUserRole() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      setState(() => isLoggedIn = true);

      final querySnapshot = await FirebaseFirestore.instance
          .collection('User')
          .where('UserEmail', isEqualTo: user.email)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        setState(() => userRole = querySnapshot.docs.first['role']);
      }
    } else {
      setState(() {
        isLoggedIn = false;
        userRole = null;
      });
    }
  }

  Widget _drawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    bool isSelected = selectedDrawerItem == title;

    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? Colors.white : Colors.green.shade700,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontSize: 16,
        ),
      ),
      tileColor: isSelected ? Colors.green.shade700 : null,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      onTap: onTap,
    );
  }

  Widget _buildDrawer(BuildContext context) {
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
              Navigator.pop(context);
            },
          ),

          _drawerItem(
            icon: Icons.photo_album,
            title: "Image Gallery",
            onTap: () {
              setState(() => selectedDrawerItem = "Image Gallery");
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GalleryScreen()),
              );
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
                      selectedDrawerItem = "About Us";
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

  @override
  Widget build(BuildContext context) {
    if (!isLoggedIn) {
      Future.microtask(() {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const Login()),
        );
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      drawer: _buildDrawer(context),
      appBar: AppBar(
        title: const Text('About Us'),
        backgroundColor: Colors.green.shade700,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ------------------ REPLACED NETWORK IMAGE WITH ASSET IMAGE ------------------
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Text(
                    'Driving a Sustainable Future',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B5E20),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/about.png', // <<----------- ASSET IMAGE
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Sustainable Living Guide is dedicated to helping individuals reduce their environmental impact.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.black87),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              'Sustainability Highlights',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1B5E20),
              ),
            ),

            const SizedBox(height: 16),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              children: const [
                HighlightCard(
                    icon: Icons.recycling,
                    title: 'Recycling',
                    subtitle: 'Promoting zero waste lifestyle'),
                HighlightCard(
                    icon: Icons.bolt,
                    title: 'Energy',
                    subtitle: 'Efficient energy use'),
                HighlightCard(
                    icon: Icons.water_drop,
                    title: 'Water',
                    subtitle: 'Save & reuse water'),
                HighlightCard(
                    icon: Icons.forest,
                    title: 'Forests',
                    subtitle: 'Planting trees'),
              ],
            ),

            const SizedBox(height: 30),

            const Text(
              'Our Working Process',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1B5E20),
              ),
            ),

            const SizedBox(height: 16),

            const ProcessStep(number: '01', title: 'Consultation & Assessment'),
            const ProcessStep(number: '02', title: 'Planning & Design'),
            const ProcessStep(number: '03', title: 'Implementation & Integration'),
            const ProcessStep(number: '04', title: 'Monitoring & Support'),
          ],
        ),
      ),
    );
  }
}

// ======================= WIDGETS =========================

class HighlightCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const HighlightCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.2),
            blurRadius: 6,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.green, size: 40),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1B5E20),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

class ProcessStep extends StatelessWidget {
  final String number;
  final String title;

  const ProcessStep({
    super.key,
    required this.number,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.15),
            blurRadius: 5,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green.shade100,
          child: Text(
            number,
            style: const TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Color(0xFF1B5E20),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
