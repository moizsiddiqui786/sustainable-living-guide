import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SustainableRecipesPage extends StatefulWidget {
  const SustainableRecipesPage({super.key});

  @override
  State<SustainableRecipesPage> createState() => _SustainableRecipesPageState();
}

class _SustainableRecipesPageState extends State<SustainableRecipesPage> {
  List<bool> _expanded = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[50],
      appBar: AppBar(
        title: const Text('Sustainable Recipes & Meal Planning'),
        backgroundColor: Colors.green[700],
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('recipes')
              .orderBy('timestamp', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final docs = snapshot.data!.docs;
            if (_expanded.length != docs.length) {
              _expanded = List.generate(docs.length, (_) => false);
            }

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Healthy & Eco-Friendly Recipes",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Wholesome meals that are good for your body and kind to the planet. Tap a recipe to view full details.",
                    style: TextStyle(fontSize: 16, color: Colors.black87),
                  ),
                  const SizedBox(height: 20),
                  for (int i = 0; i < docs.length; i++) _buildRecipeCard(i, docs[i]),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildRecipeCard(int index, QueryDocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final isExpanded = _expanded[index];

    Uint8List? imageBytes;
    if (data['image'] != null) {
      try {
        imageBytes = base64Decode(data['image']);
      } catch (_) {
        imageBytes = null;
      }
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          _expanded[index] = !isExpanded;
        });
      },
      child: Card(
        elevation: 4,
        margin: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (imageBytes != null)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.memory(
                  imageBytes,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data['name'] ?? '',
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.green)),
                  const SizedBox(height: 6),
                  Text(data['description'] ?? '',
                      style: const TextStyle(fontSize: 14, color: Colors.black87)),
                  if (isExpanded) ...[
                    const SizedBox(height: 10),
                    const Text("🧂 Ingredients:",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    if (data['ingredients'] != null)
                      for (var item in (data['ingredients'] as String).split(','))
                        Padding(
                          padding: const EdgeInsets.only(left: 8.0, top: 2),
                          child: Text("• ${item.trim()}"),
                        ),
                    const SizedBox(height: 10),
                    const Text("👩‍🍳 Steps:",
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    if (data['steps'] != null)
                      for (var step in (data['steps'] as String).split(',')) // store as comma-separated
                        Padding(
                          padding: const EdgeInsets.only(left: 8.0, top: 2),
                          child: Text("• ${step.trim()}"),
                        ),
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton(
                        onPressed: () {
                          setState(() {
                            _expanded[index] = false;
                          });
                        },
                        child: Text(
                          "Close Recipe ▲",
                          style: TextStyle(
                              color: Colors.green[700], fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ] else
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        "View Recipe ▼",
                        style: TextStyle(
                            color: Colors.green[700], fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
