import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'home.dart';
import 'aboutus.dart';
import 'gallery.dart';
import 'admindashboard.dart';
import 'login.dart';

class ContactUs extends StatefulWidget {
  const ContactUs({super.key});

  @override
  State<ContactUs> createState() => _ContactUsState();
}

class _ContactUsState extends State<ContactUs> {
  String? userRole;
  bool isLoggedIn = false;
  String selectedDrawerItem = "Contact Us";

  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserRole();
  }

  void _loadUserRole() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      setState(() => isLoggedIn = true);

      final snap = await FirebaseFirestore.instance
          .collection('User')
          .where('UserEmail', isEqualTo: user.email)
          .get();

      if (snap.docs.isNotEmpty) {
        setState(() => userRole = snap.docs.first['role']);
      }
    } else {
      setState(() {
        isLoggedIn = false;
        userRole = null;
      });
    }
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      // Save the message to Firebase Firestore
      await FirebaseFirestore.instance.collection("ContactMessages").add({
        "name": _nameController.text.trim(),
        "email": _emailController.text.trim(),
        "message": _messageController.text.trim(),
        "timestamp": Timestamp.now(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your message has been sent!')),
      );

      _nameController.clear();
      _emailController.clear();
      _messageController.clear();
    }
  }

  Widget _buildTextField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            border: InputBorder.none,
            labelText: label,
            prefixIcon: Icon(icon, color: Colors.green.shade700),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter $label';
            }
            if (label == 'Email' &&
                !RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
              return 'Enter a valid email';
            }
            return null;
          },
        ),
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
              Navigator.pop(context);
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
                      selectedDrawerItem = "Contact Us";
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
        title: const Text('Contact Us'),
        centerTitle: true,
        backgroundColor: Colors.green.shade700,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildTextField(
                label: 'Name',
                icon: Icons.person,
                controller: _nameController,
              ),
              const SizedBox(height: 15),
              _buildTextField(
                label: 'Email',
                icon: Icons.email,
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 15),
              _buildTextField(
                label: 'Message',
                icon: Icons.message,
                controller: _messageController,
                maxLines: 5,
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                  ),
                  child: const Text(
                    'Submit',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
