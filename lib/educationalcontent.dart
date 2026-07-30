import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EducationalContentScreen extends StatelessWidget {
  const EducationalContentScreen({super.key});

  // 🌐 Helper function to open URLs
  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $url';
    }
  }

  // 🎨 Icon selector based on type
  IconData _getIcon(String type) {
    switch (type) {
      case "Article":
        return Icons.article_outlined;
      case "Video":
        return Icons.play_circle_outline;
      case "Infographic":
        return Icons.image_outlined;
      default:
        return Icons.info_outline;
    }
  }

  // 🎨 Color selector based on type
  Color _getColor(String type) {
    switch (type) {
      case "Article":
        return Colors.green;
      case "Video":
        return Colors.red;
      case "Infographic":
        return Colors.blue;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Educational Content"),
        backgroundColor: Colors.green.shade700,
        elevation: 0,
      ),

      // 🔥 Firebase Stream
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection("education_content")
            .orderBy("timestamp", descending: true)
            .snapshots(),

        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text(
                "No educational content found.",
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final content = docs[index].data();

              final String type = content["type"];
              final String title = content["title"];
              final String desc = content["desc"];
              final String link = content["link"];

              final Color color = _getColor(type);
              final IconData icon = _getIcon(type);

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 10),
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: color.withOpacity(0.15),
                            child: Icon(icon, color: color),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            type,
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        desc,
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.black87,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () => _launchURL(link),
                          icon: const Icon(Icons.open_in_new, size: 18),
                          label: const Text("Open"),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.green.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
