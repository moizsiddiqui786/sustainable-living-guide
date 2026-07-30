import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WasteReductionScreen extends StatefulWidget {
  const WasteReductionScreen({super.key});

  @override
  State<WasteReductionScreen> createState() => _WasteReductionScreenState();
}

class _WasteReductionScreenState extends State<WasteReductionScreen> {
  final recyclingController = TextEditingController();
  final compostingController = TextEditingController();
  final plasticController = TextEditingController();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? userId;
  double score = 0;

  @override
  void initState() {
    super.initState();
    userId = _auth.currentUser?.uid;
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    if (userId == null) return;

    final doc = await _firestore.collection('user_waste').doc(userId).get();
    if (doc.exists) {
      final data = doc.data()!;
      recyclingController.text = (data['recycling'] ?? '').toString();
      compostingController.text = (data['composting'] ?? '').toString();
      plasticController.text = (data['plastic'] ?? '').toString();
      setState(() {
        score = _calculateScoreFromData(
          recycling: data['recycling']?.toDouble() ?? 0,
          composting: data['composting']?.toDouble() ?? 0,
          plastic: data['plastic']?.toDouble() ?? 0,
        );
      });
    }
  }

  double _calculateScoreFromData(
      {required double recycling,
      required double composting,
      required double plastic}) {
    return (recycling * 2 + composting * 3) - (plastic * 1.5);
  }

  Future<void> _saveUserData() async {
    if (userId == null) return;
    final recycling = double.tryParse(recyclingController.text) ?? 0;
    final composting = double.tryParse(compostingController.text) ?? 0;
    final plastic = double.tryParse(plasticController.text) ?? 0;

    score = _calculateScoreFromData(
      recycling: recycling,
      composting: composting,
      plastic: plastic,
    );

    await _firestore.collection('user_waste').doc(userId).set({
      'recycling': recycling,
      'composting': composting,
      'plastic': plastic,
      'score': score,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    setState(() {});
  }

  String getTip(double value) {
    if (value > 15) {
      return "🌟 Fantastic! You're a waste reduction hero. Keep it up!";
    } else if (value > 5) {
      return "👍 Good job! Try increasing composting and cutting down single-use plastics.";
    } else {
      return "♻️ Let's improve! Start by recycling daily and avoiding disposable plastics.";
    }
  }

  @override
  void dispose() {
    recyclingController.dispose();
    compostingController.dispose();
    plasticController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Waste Reduction Tracker"),
        backgroundColor: Colors.green.shade700,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Track your waste reduction efforts:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: recyclingController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Items Recycled (per week)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: compostingController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Composting (kg per week)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: plasticController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Single-use Plastics Used (per week)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveUserData,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
              child: const Text("Calculate My Progress"),
            ),
            const SizedBox(height: 24),
            if (score != 0) ...[
              Text(
                "Your Waste Reduction Score: ${score.toStringAsFixed(1)}",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                getTip(score),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 30),
              const Divider(),
              const Text(
                "♻️ Tips to Improve Waste Management:",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green),
              ),
              const SizedBox(height: 8),
              const Text("• Use reusable bottles, bags, and containers."),
              const Text("• Compost kitchen waste regularly."),
              const Text("• Avoid products with excess packaging."),
              const Text("• Donate or repurpose old items."),
              const Text("• Buy in bulk to reduce packaging waste."),
            ],
          ],
        ),
      ),
    );
  }
}
