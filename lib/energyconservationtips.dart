import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EnergyConservationTipsScreen extends StatefulWidget {
  const EnergyConservationTipsScreen({super.key});

  @override
  State<EnergyConservationTipsScreen> createState() =>
      _EnergyConservationTipsScreenState();
}

class _EnergyConservationTipsScreenState
    extends State<EnergyConservationTipsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Set<String> _completedTips = {}; // store tip IDs completed by this user
  String? userId;

  @override
  void initState() {
    super.initState();
    userId = _auth.currentUser?.uid;
    _loadUserProgress();
  }

  Future<void> _loadUserProgress() async {
    if (userId == null) return;
    final doc =
        await _firestore.collection('user_progress').doc(userId).get();
    if (doc.exists) {
      final data = doc.data()!;
      final completed = List<String>.from(data['completedTips'] ?? []);
      setState(() {
        _completedTips = completed.toSet();
      });
    }
  }

  Future<void> _markCompleted(String tipId) async {
    if (userId == null) return;
    setState(() {
      _completedTips.add(tipId);
    });
    await _firestore.collection('user_progress').doc(userId).set({
      'completedTips': _completedTips.toList(),
    }, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Energy Conservation Checklist"),
        backgroundColor: Colors.green.shade700,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('energy_tips')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final tips = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: tips.length,
            itemBuilder: (context, index) {
              final doc = tips[index];
              final data = doc.data() as Map<String, dynamic>;
              final icon = data['iconCodePoint'] != null
                  ? IconData(data['iconCodePoint'], fontFamily: 'MaterialIcons')
                  : Icons.energy_savings_leaf;

              final completed = _completedTips.contains(doc.id);

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                child: CheckboxListTile(
                  activeColor: Colors.green.shade700,
                  value: completed,
                  onChanged: completed
                      ? null // cannot uncheck
                      : (_) => _markCompleted(doc.id),
                  secondary: Icon(icon, color: Colors.green.shade700, size: 30),
                  title: Text(
                    data['title'] ?? '',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      decoration: completed
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      data['details'] ?? '',
                      style: TextStyle(
                        color: completed ? Colors.grey : Colors.grey.shade800,
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.green.shade700,
        icon: const Icon(Icons.check_circle),
        label: StreamBuilder<QuerySnapshot>(
          stream: _firestore.collection('energy_tips').snapshots(),
          builder: (context, snapshot) {
            final total = snapshot.hasData ? snapshot.data!.docs.length : 0;
            final completed = _completedTips.length;
            return Text("Completed $completed/$total");
          },
        ),
        onPressed: () {},
      ),
    );
  }
}
