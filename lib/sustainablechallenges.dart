import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SustainableChallengesPage extends StatefulWidget {
  const SustainableChallengesPage({Key? key}) : super(key: key);

  @override
  _SustainableChallengesPageState createState() =>
      _SustainableChallengesPageState();
}

class _SustainableChallengesPageState extends State<SustainableChallengesPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
    String userId = _auth.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Sustainable Living Challenges"),
        backgroundColor: Colors.green.shade700,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("sustainable_challenges")
            .orderBy("timestamp", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final tasks = List.from(data["tasks"] ?? []);

              // User-specific progress document
              return StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("sustainable_challenges")
                    .doc(docs[index].id)
                    .collection("users_progress")
                    .doc(userId)
                    .snapshots(),
                builder: (context, userSnap) {
                  bool isJoined = false;
                  Map checkedTasks = {};
                  double progress = 0.0;

                  if (userSnap.hasData && userSnap.data!.exists) {
                    final userData = userSnap.data!.data() as Map<String, dynamic>;
                    isJoined = true;
                    checkedTasks = Map.from(userData["checkedTasks"] ?? {});
                    progress = (userData["progress"] ?? 0.0).toDouble();
                  }

                  void toggleDay(int dayIndex) {
                    if (progress == 1.0) return; // Prevent changes after completion

                    setState(() {
                      checkedTasks["day$dayIndex"] =
                          !(checkedTasks["day$dayIndex"] ?? false);

                      // Update progress
                      int completed = checkedTasks.values
                          .where((val) => val == true)
                          .length;
                      progress = completed / tasks.length;

                      // Save to Firestore
                      FirebaseFirestore.instance
                          .collection("sustainable_challenges")
                          .doc(docs[index].id)
                          .collection("users_progress")
                          .doc(userId)
                          .set({
                        "checkedTasks": checkedTasks,
                        "progress": progress,
                        "joinedAt": FieldValue.serverTimestamp(),
                      }, SetOptions(merge: true));
                    });
                  }

                  return Card(
                    elevation: 3,
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data["title"] ?? "",
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            data["description"] ?? "",
                            style: const TextStyle(fontSize: 16),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "Duration: ${data["duration"] ?? ""}",
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 10),

                          // Join / Completed button
                          ElevatedButton(
                            onPressed: (isJoined || progress == 1.0)
                                ? null
                                : () {
                                    // Join challenge
                                    FirebaseFirestore.instance
                                        .collection("sustainable_challenges")
                                        .doc(docs[index].id)
                                        .collection("users_progress")
                                        .doc(userId)
                                        .set({
                                      "checkedTasks": {},
                                      "progress": 0.0,
                                      "joinedAt": FieldValue.serverTimestamp(),
                                    });
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: progress == 1.0
                                  ? Colors.green.shade900
                                  : isJoined
                                      ? Colors.grey
                                      : Colors.green.shade700,
                            ),
                            child: Text(
                                progress == 1.0
                                    ? "Completed"
                                    : isJoined
                                        ? "Joined"
                                        : "Join Challenge"),
                          ),

                          const SizedBox(height: 10),

                          // Tasks or Completed
                          if (isJoined) ...[
                            if (progress < 1.0) ...[
                              const Text(
                                "Tasks:",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 5),
                              ...List.generate(tasks.length, (i) {
                                return CheckboxListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                      "Day ${tasks[i]["day"]}: ${tasks[i]["text"]}"),
                                  value: checkedTasks["day$i"] ?? false,
                                  onChanged: (_) => toggleDay(i),
                                );
                              }),
                            ] else ...[
                              const Center(
                                child: Text(
                                  "🎉 Completed!",
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green),
                                ),
                              )
                            ],
                            const SizedBox(height: 10),
                            LinearProgressIndicator(
                              value: progress,
                              backgroundColor: Colors.grey[300],
                              color: Colors.green.shade700,
                              minHeight: 8,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            const SizedBox(height: 6),
                            Text("Progress: ${(progress * 100).toInt()}%"),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
