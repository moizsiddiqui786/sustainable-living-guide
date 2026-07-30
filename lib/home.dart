import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'carbontracker.dart';
import 'ecoproductsuggestions.dart';
import 'sustainablechallenges.dart';
import 'greencertifications.dart';
import 'wastereduction.dart';
import 'sustainablerecipes.dart';
import 'energyconservationtips.dart';
import 'ecotravelsuggestions.dart';
import 'communityforum.dart';
import 'sustainabilitydashboard.dart';
import 'educationalcontent.dart';
import 'aboutus.dart';
import 'contactus.dart';
import 'gallery.dart';
import 'admindashboard.dart';
import 'userprofile.dart';
import 'login.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  bool _isSearching = false;
  String _searchQuery = '';

  String? userRole;
  bool isLoggedIn = false;

  String selectedDrawer = "Home"; // Added for drawer highlight

  // ----------------- SLIDER IMAGES -----------------
  final List<String> imageUrls = [
    'assets/b1.jpg',
    'assets/b2.jpg',
    'assets/b3.jpg',
  ];

  // ----------------- FEATURES LIST -----------------
  final List<Map<String, dynamic>> features = [];

  @override
  void initState() {
    super.initState();
    _loadUserRole();

    features.addAll([
      {"title": "Carbon Footprint Tracker", "img": "assets/box.jpg", "screen": const CarbonFootprintScreen()},
      {"title": "Eco-friendly Product Suggestions", "img": "assets/box.jpg", "screen": const EcoProductSuggestionsScreen()},
      {"title": "Sustainable Living Challenges", "img": "assets/box.jpg", "screen": const SustainableChallengesPage()},
      {"title": "Green Certification Labels", "img": "assets/box.jpg", "screen": const GreenCertificationsScreen()},
      {"title": "Waste Reduction Tracker", "img": "assets/box.jpg", "screen": const WasteReductionScreen()},
      {"title": "Sustainable Recipes & Meal Planning", "img": "assets/box.jpg", "screen": const SustainableRecipesPage()},
      {"title": "Energy Conservation Tips", "img": "assets/box.jpg", "screen": const EnergyConservationTipsScreen()},
      {"title": "Eco-Travel Suggestions", "img": "assets/box.jpg", "screen": const EcoTravelSuggestionsScreen()},
      {"title": "Community Forum & Support", "img": "assets/box.jpg", "screen": const CommunityForumScreen()},
      {"title": "Sustainability Progress Dashboard", "img": "assets/box.jpg", "screen": const SustainabilityDashboardScreen()},
      {"title": "Educational Content", "img": "assets/box.jpg", "screen": const EducationalContentScreen()},
    ]);

    // Auto slide
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 3));
      if (!mounted) return false;
      setState(() => _currentPage = (_currentPage + 1) % imageUrls.length);
      _pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
      return true;
    });
  }

  // Load user role
  void _loadUserRole() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      setState(() => isLoggedIn = true);

      final querySnapshot = await FirebaseFirestore.instance
          .collection('User')
          .where('UserEmail', isEqualTo: user.email)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        userRole = querySnapshot.docs.first['role'];
      } else {
        userRole = null;
      }
    } else {
      isLoggedIn = false;
      userRole = null;
    }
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
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Search filter
    final filteredFeatures = features
        .where((feature) =>
            feature["title"].toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      // AppBar
      appBar: AppBar(
        backgroundColor: Colors.green.shade700,
        title: const Text(
          'Sustainable Living Guide App',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () => setState(() => _isSearching = !_isSearching),
          ),
          IconButton(
            icon: const Icon(Icons.person, color: Colors.white),
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const UserProfileScreen()));
            },
          ),
        ],
      ),

      // Drawer
      drawer: _buildDrawer(),

      // Body
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Search Bar
              if (_isSearching)
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search features...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        setState(() {
                          _isSearching = false;
                          _searchQuery = '';
                        });
                      },
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),

              const SizedBox(height: 16),

              // Slider
              SizedBox(
                height: 180,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: imageUrls.length,
                  itemBuilder: (context, index) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(imageUrls[index], fit: BoxFit.cover),
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),

              // ----------------- FEATURES SECTION -------------------
              Column(
                children: [
                  // NORMAL GRID (ALL ITEMS EXCEPT LAST)
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredFeatures.length - 1,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 1.1,
                    ),
                    itemBuilder: (context, index) {
                      final item = filteredFeatures[index];

                      return InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => item["screen"]),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            image: DecorationImage(
                              image: AssetImage(item["img"]),
                              fit: BoxFit.cover,
                              colorFilter: ColorFilter.mode(
                                  Colors.black.withOpacity(0.35), BlendMode.darken),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              item["title"],
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  // LAST CARD FULL WIDTH
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => filteredFeatures.last["screen"]),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      height: 140,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        image: DecorationImage(
                          image: AssetImage(filteredFeatures.last["img"]),
                          fit: BoxFit.cover,
                          colorFilter: ColorFilter.mode(
                              Colors.black.withOpacity(0.35), BlendMode.darken),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          filteredFeatures.last["title"],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Drawer
  Drawer _buildDrawer() {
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
                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          _drawerItem(Icons.home, "Home", () {
            Navigator.pop(context);
          }),

          _drawerItem(Icons.info_outline, "About Us", () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutUsPage()));
          }),

          _drawerItem(Icons.photo_album, "Image Gallery", () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const GalleryScreen()));
          }),

          _drawerItem(Icons.contact_page, "Contact Us", () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const ContactUs()));
          }),

          if (userRole == "admin")
            _drawerItem(Icons.admin_panel_settings, "Admin Dashboard", () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminDashboard()));
            }),

          const Divider(),

          _drawerItem(Icons.logout, "Logout", () async {
            await FirebaseAuth.instance.signOut();
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Login()));
          }),
        ],
      ),
    );
  }

  // Drawer Item Builder
  Widget _drawerItem(IconData icon, String title, VoidCallback onTap) {
    final bool isSelected = selectedDrawer == title;

    return ListTile(
      leading: Icon(icon, color: isSelected ? Colors.white : Colors.green),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.black,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      tileColor: isSelected ? Colors.green : null,
      onTap: () {
        setState(() => selectedDrawer = title);
        onTap();
      },
    );
  }
}
