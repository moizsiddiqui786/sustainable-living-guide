import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// PAGES  
import 'user_feedback.dart';
import 'livingchallenges.dart';
import 'eco_travel_dashboard.dart';
import 'eco_products_admin.dart';
import 'addeducation_content.dart';
import 'manage_recipe.dart';
import 'energy_tips_admin.dart';
import 'home.dart';
import 'login.dart';
import 'admin_contact_messages.dart';

void main() {
  runApp(const AdminDashboard());
}

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Admin Dashboard',
      debugShowCheckedModeBanner: false,
      home: const AdminDashboardPage(),
    );
  }
}

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  String selectedPage = "Dashboard";

  Widget _buildPage(String page) {
    switch (page) {
      case "User Feedback":
        return const UserFeedbackScreen();
      case "Living Challenges":
        return const AdminChallengeScreen();
      case "Eco Travel":
        return const EcoTravelAdminPage();
      case "Eco Products":
        return const EcoProductsAdminPage();
      case "Education Content":
        return const AddEducationContent();
      case "Manage Recipes":
        return const ManageRecipesPage();
      case "Energy Tips":
        return const EnergyTipsAdminPage();
      case "Show Contacts":
        return const AdminContactMessages();
      default:
        return _buildDashboardUI();
    }
  }

  Widget _buildDashboardUI() {
    return FutureBuilder(
      future: _fetchStats(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        }

        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final stats = snapshot.data as Map<String, int>;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _statCard("Users", stats["users"]!, Colors.blue),
                  _statCard("Feedback", stats["feedback"]!, Colors.green),
                ],
              ),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _statCard("Challenges", stats["challenges"]!, Colors.orange),
                  _statCard("Education", stats["education"]!, Colors.purple),
                ],
              ),
              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 4,
                      color: Colors.black12,
                    )
                  ],
                  borderRadius: BorderRadius.circular(12),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Latest User Feedback",
                        style:
                            TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const Divider(),

                    FutureBuilder(
                      future: FirebaseFirestore.instance
                          .collection("community_posts")
                          .orderBy("timestamp", descending: true)
                          .limit(5)
                          .get(),
                      builder: (context, snap) {
                        if (snap.hasError) {
                          return Text("Error: ${snap.error}");
                        }

                        if (!snap.hasData) {
                          return const Center(child: CircularProgressIndicator());
                        }

                        final data = snap.data!.docs;

                        return Column(
                          children: data.map((doc) {
                            return ListTile(
                              title: Text(doc["message"]),
                              subtitle: Text("User: ${doc["userName"]}"),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<Map<String, int>> _fetchStats() async {
    int users = (await FirebaseFirestore.instance.collection("User").get()).docs.length;
    int feedback = (await FirebaseFirestore.instance.collection("community_posts").get()).docs.length;
    int challenges = (await FirebaseFirestore.instance.collection("sustainable_challenges").get()).docs.length;
    int education = 0; 

    return {
      "users": users,
      "feedback": feedback,
      "challenges": challenges,
      "education": education,
    };
  }

  Widget _statCard(String title, int value, Color color) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text("$value",
              style: TextStyle(
                  fontSize: 28,
                  color: color,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(title,
              style: TextStyle(
                fontSize: 16,
                color: color,
              )),
        ],
      ),
    );
  }

  // ---------------------------------------------
  // 🔐 LOGOUT (SESSION FORCE EXPIRE)
  // ---------------------------------------------
  Future<void> _handleLogout(BuildContext context) async {
    Navigator.pop(context);

    // 🔥 SESSION FULLY TERMINATE
    await FirebaseAuth.instance.signOut();
    await FirebaseAuth.instance.signOut(); // double logout → no cached session

    // 🔥 Make Login compulsory after logout
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const Login()),
      (route) => false,
    );
  }

  void _handleGoBackToUser(BuildContext context) {
    Navigator.pop(context);

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(selectedPage),
        centerTitle: true,
        backgroundColor: Colors.green.shade700,
      ),

      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.green.shade700),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.admin_panel_settings,
                      size: 60, color: Colors.white),
                  SizedBox(height: 8),
                  Text("Admin Dashboard",
                      style: TextStyle(color: Colors.white, fontSize: 18)),
                ],
              ),
            ),

            _drawerItem("Dashboard", Icons.dashboard),
            _drawerItem("User Feedback", Icons.feedback),
            _drawerItem("Living Challenges", Icons.people),
            _drawerItem("Eco Travel", Icons.location_on),
            _drawerItem("Eco Products", Icons.shopping_bag),
            _drawerItem("Education Content", Icons.menu_book),
            _drawerItem("Manage Recipes", Icons.book),
            _drawerItem("Energy Tips", Icons.lightbulb),
            _drawerItem("Show Contacts", Icons.contact_mail),

            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Logout"),
              onTap: () => _handleLogout(context),
            ),
            ListTile(
              leading: const Icon(Icons.arrow_back, color: Colors.blue),
              title: const Text("Go Back to User App"),
              onTap: () => _handleGoBackToUser(context),
            ),
          ],
        ),
      ),

      body: _buildPage(selectedPage),
    );
  }

  Widget _drawerItem(String label, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: Colors.green.shade700),
      title: Text(label),
      selected: selectedPage == label,
      selectedTileColor: Colors.transparent,
      onTap: () {
        setState(() => selectedPage = label);
        Navigator.pop(context);
      },
    );
  }
}
