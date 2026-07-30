import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SustainabilityDashboardScreen extends StatefulWidget {
  const SustainabilityDashboardScreen({super.key});

  @override
  State<SustainabilityDashboardScreen> createState() =>
      _SustainabilityDashboardScreenState();
}

class _SustainabilityDashboardScreenState
    extends State<SustainabilityDashboardScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? userId;

  double carbonProgress = 0;
  double wasteProgress = 0;
  double challengesProgress = 0;
  double overallProgressPercentage = 0;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    userId = _auth.currentUser?.uid;
    if (userId != null) {
      _loadProgress();
    }
  }

  Future<void> _loadProgress() async {
    setState(() => isLoading = true);

    try {
      // 1️⃣ CARBON FOOTPRINT PROGRESS
      final carbonDoc =
          await _firestore.collection("carbon_footprints").doc(userId).get();

      if (carbonDoc.exists) {
        final data = carbonDoc.data()!;
        final totalRaw = data['totalFootprint'];
        double totalValue = 0;
        if (totalRaw is num) {
          totalValue = totalRaw.toDouble();
        } else if (totalRaw is String) {
          totalValue = double.tryParse(totalRaw) ?? 0;
        }

        carbonProgress = (1 - (totalValue / 50)).clamp(0.0, 1.0);
      } else {
        carbonProgress = 0;
      }

      // 2️⃣ WASTE REDUCTION PROGRESS
      final wasteDoc =
          await _firestore.collection("user_waste").doc(userId).get();

      if (wasteDoc.exists) {
        final d = wasteDoc.data()!;
        final recycling = (d['recycling'] ?? 0).toDouble();
        final composting = (d['composting'] ?? 0).toDouble();
        final plastic = (d['plastic'] ?? 0).toDouble();

        final score = (recycling * 2 + composting * 3) - (plastic * 1.5);
        wasteProgress = (score / 20).clamp(0.0, 1.0);
      } else {
        wasteProgress = 0;
      }

      // 3️⃣ SUSTAINABLE CHALLENGES PROGRESS
      double totalChallengeProgress = 0;
      int challengeCount = 0;

      final challengesSnapshot =
          await _firestore.collection("sustainable_challenges").get();

      for (var c in challengesSnapshot.docs) {
        final userProgressDoc = await c.reference
            .collection("users_progress")
            .doc(userId)
            .get();

        if (userProgressDoc.exists) {
          final p = (userProgressDoc['progress'] ?? 0).toDouble();
          totalChallengeProgress += p;
          challengeCount++;
        }
      }

      if (challengeCount > 0) {
        challengesProgress = totalChallengeProgress / challengeCount;
      } else {
        challengesProgress = 0;
      }

      // 🌟 CALCULATE OVERALL PROGRESS
      overallProgressPercentage =
          ((carbonProgress + wasteProgress + challengesProgress) / 3)
              .clamp(0.0, 1.0);

      // 💾 SAVE TO FIRESTORE
      await _firestore.collection("user_progress").doc(userId).set({
        'overallProgress': overallProgressPercentage,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint("Error loading progress: $e");
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sustainability Dashboard"),
        backgroundColor: Colors.green.shade700,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (overallProgressPercentage > 0.70)
                  _buildCongratulationsCard(),

                _buildSummaryCard(overallProgressPercentage),

                _buildProgressTile(
                  title: "Carbon Footprint",
                  color: Colors.teal,
                  icon: Icons.eco,
                  progress: carbonProgress,
                ),

                _buildProgressTile(
                  title: "Waste Reduction",
                  color: Colors.orange,
                  icon: Icons.delete_outline,
                  progress: wasteProgress,
                ),

                _buildProgressTile(
                  title: "Sustainable Challenges",
                  color: Colors.lightGreen,
                  icon: Icons.energy_savings_leaf,
                  progress: challengesProgress,
                ),

                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _loadProgress,
                  icon: const Icon(Icons.refresh),
                  label: const Text("Refresh Progress"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(14),
                  ),
                )
              ],
            ),
    );
  }

  Widget _buildCongratulationsCard() {
    return Card(
      color: Colors.green.shade100,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: const [
            Icon(Icons.emoji_events, color: Colors.green, size: 40),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                "🎉 Congratulations! You're doing amazing in your sustainability journey!",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(double progress) {
    return Card(
      color: Colors.green.shade50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              "Overall Sustainability Score",
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
            ),
            const SizedBox(height: 10),
            Text(
              "${(progress * 100).toStringAsFixed(0)}%",
              style: const TextStyle(fontSize: 22),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: Colors.grey[300],
              color: Colors.green,
              borderRadius: BorderRadius.circular(8),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressTile({
    required String title,
    required double progress,
    required Color color,
    required IconData icon,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withOpacity(0.2),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                )
              ],
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: progress,
              color: color,
              backgroundColor: Colors.grey[300],
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 6),
            Text("Progress: ${(progress * 100).toStringAsFixed(0)}%"),
          ],
        ),
      ),
    );
  }
}
