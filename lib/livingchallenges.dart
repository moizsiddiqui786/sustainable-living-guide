import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminChallengeScreen extends StatefulWidget {
  const AdminChallengeScreen({super.key});

  @override
  State<AdminChallengeScreen> createState() => _AdminChallengeScreenState();
}

class _AdminChallengeScreenState extends State<AdminChallengeScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String _selectedDuration = '1 Day';
  int totalDays = 1;

  List<TextEditingController> dayControllers = [TextEditingController()];
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ---------------- ADD CHALLENGE ----------------
  Future<void> addChallenge() async {
    if (_titleController.text.isEmpty) return;

    String userId = _auth.currentUser!.uid;

    List<Map<String, dynamic>> tasks = [];
    for (int i = 0; i < totalDays; i++) {
      tasks.add({
        "day": i + 1,
        "text": dayControllers[i].text,
      });
    }

    final challengeData = {
      "title": _titleController.text,
      "description": _descriptionController.text,
      "duration": "$totalDays Days",
      "timestamp": FieldValue.serverTimestamp(),
      "tasks": tasks,
      "userId": userId,
    };

    await FirebaseFirestore.instance
        .collection("sustainable_challenges")
        .add(challengeData);

    _titleController.clear();
    _descriptionController.clear();
    _selectedDuration = "1 Day";
    totalDays = 1;
    dayControllers = [TextEditingController()];

    setState(() {});
  }

  // ---------------- DELETE ----------------
  void deleteChallenge(String docId) {
    FirebaseFirestore.instance
        .collection("sustainable_challenges")
        .doc(docId)
        .delete();
  }

  // ---------------- EDIT CHALLENGE ----------------
  void editChallengeDialog(String docId, Map<String, dynamic> data) {
    TextEditingController title = TextEditingController(text: data["title"]);
    TextEditingController desc = TextEditingController(text: data["description"]);

    int editDays = data["tasks"].length;
    List<TextEditingController> editTaskControllers =
        List.generate(editDays, (i) => TextEditingController(text: data["tasks"][i]["text"]));

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Challenge"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: title,
                  decoration: const InputDecoration(
                    labelText: "Title",
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: desc,
                  decoration: const InputDecoration(
                    labelText: "Description",
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                ),
                const SizedBox(height: 15),
                const Text("Edit Day-wise Tasks"),

                ...List.generate(editDays, (i) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: TextField(
                      controller: editTaskControllers[i],
                      decoration: InputDecoration(
                        labelText: "Day ${i + 1} Task",
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text("Cancel"),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              child: const Text("Save"),
              onPressed: () {
                List<Map<String, dynamic>> updatedTasks = [];
                for (int i = 0; i < editDays; i++) {
                  updatedTasks.add({
                    "day": i + 1,
                    "text": editTaskControllers[i].text,
                  });
                }

                FirebaseFirestore.instance
                    .collection("sustainable_challenges")
                    .doc(docId)
                    .update({
                  "title": title.text,
                  "description": desc.text,
                  "tasks": updatedTasks,
                });

                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------------- ADD NEW ----------------
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withOpacity(0.2),
                    blurRadius: 5,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Add New Challenge",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 14),

                  TextField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      labelText: "Challenge Title",
                      filled: true,
                      fillColor: Colors.green.shade50,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),

                  const SizedBox(height: 12),

                  TextField(
                    controller: _descriptionController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: "Description",
                      filled: true,
                      fillColor: Colors.green.shade50,
                      contentPadding: const EdgeInsets.all(14),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),

                  const SizedBox(height: 12),

                  DropdownButton<String>(
                    value: _selectedDuration,
                    onChanged: (value) {
                      setState(() {
                        _selectedDuration = value!;
                        totalDays = int.parse(value.split(" ")[0]);
                        dayControllers =
                            List.generate(totalDays, (index) => TextEditingController());
                      });
                    },
                    items: [
                      '1 Day', '2 Days', '3 Days', '4 Days', '5 Days', '6 Days', '7 Days'
                    ].map((item) {
                      return DropdownMenuItem(value: item, child: Text(item));
                    }).toList(),
                  ),

                  const SizedBox(height: 12),

                  ...List.generate(totalDays, (index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TextField(
                        controller: dayControllers[index],
                        decoration: InputDecoration(
                          labelText: "Day ${index + 1} Challenge",
                          filled: true,
                          fillColor: Colors.green.shade50,
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    );
                  }),

                  ElevatedButton(
                    onPressed: addChallenge,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade900,
                      minimumSize: const Size(double.infinity, 45),
                    ),
                   child: const Text(
  "Add Challenge",
  style: TextStyle(
    color: Colors.white, // ✅ white color
    fontWeight: FontWeight.bold, // optional
  ),
),

                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ---------------- LIST WITH TASKS ----------------
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("sustainable_challenges")
                  .orderBy("timestamp", descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                final docs = snapshot.data!.docs;

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final tasks = List.from(data["tasks"]);

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(data["title"],
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),

                            Text(data["description"]),
                            const SizedBox(height: 10),

                            const Text("Tasks:", style: TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 5),

                            ...tasks.map((t) {
                              return Text("Day ${t["day"]}: ${t["text"]}");
                            }).toList(),

                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () => editChallengeDialog(docs[index].id, data),
                                ),

                                const Spacer(),

                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => deleteChallenge(docs[index].id),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
