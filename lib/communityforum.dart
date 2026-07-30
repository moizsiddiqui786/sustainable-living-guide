import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CommunityForumScreen extends StatefulWidget {
  const CommunityForumScreen({super.key});

  @override
  State<CommunityForumScreen> createState() => _CommunityForumScreenState();
}

class _CommunityForumScreenState extends State<CommunityForumScreen> {
  final TextEditingController _postController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String userName = '';

  @override
  void initState() {
    super.initState();
    _loadCurrentUserName();
  }

  Future<void> _loadCurrentUserName() async {
    final user = _auth.currentUser;
    if (user != null) {
      final doc = await _firestore.collection("User").doc(user.uid).get();
      if (doc.exists) {
        setState(() {
          userName = doc.data()?['UserName'] ?? 'User';
        });
      }
    }
  }

  Future<void> _addOrUpdatePost({String? postId}) async {
    final text = _postController.text.trim();
    if (text.isEmpty) return;

    final user = _auth.currentUser;
    if (user == null) return;

    if (postId == null) {
      // Add new post
      await _firestore.collection('community_posts').add({
        'userId': user.uid,
        'userName': userName,
        'message': text,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } else {
      // Update existing post
      await _firestore.collection('community_posts').doc(postId).update({
        'message': text,
        'timestamp': FieldValue.serverTimestamp(),
      });
    }

    _postController.clear();
  }

  Future<void> _deletePost(String postId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final doc = await _firestore.collection('community_posts').doc(postId).get();
    if (doc.exists && doc.data()?['userId'] == user.uid) {
      await _firestore.collection('community_posts').doc(postId).delete();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You can only delete your own posts.")),
      );
    }
  }

  void _editPost(String postId, String currentMessage) {
    _postController.text = currentMessage;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 20,
            left: 20,
            right: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _postController,
                maxLines: null,
                decoration: const InputDecoration(
                  hintText: "Edit your post...",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  _addOrUpdatePost(postId: postId);
                  Navigator.pop(context);
                },
                child: const Text("Update Post"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Community Forum & Support"),
        backgroundColor: Colors.green.shade700,
      ),
      body: Column(
        children: [
          // Input field for new post
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _postController,
                    decoration: const InputDecoration(
                      hintText: "Share your eco journey...",
                      border: OutlineInputBorder(),
                    ),
                    minLines: 1,
                    maxLines: 3,
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    shape: const CircleBorder(),
                    padding: const EdgeInsets.all(12),
                  ),
                  onPressed: () => _addOrUpdatePost(),
                  child: const Icon(Icons.send, color: Colors.white),
                ),
              ],
            ),
          ),

          // List of posts from Firestore
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection('community_posts')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      "No posts yet. Be the first to share your story!",
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }

                final posts = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: posts.length,
                  itemBuilder: (context, index) {
                    final post = posts[index];
                    final postData = post.data() as Map<String, dynamic>;
                    final postUserName = postData['userName'] ?? 'User';
                    final postUserId = postData['userId'];
                    final postMessage = postData['message'] ?? '';

                    final isOwnPost = (user != null && postUserId == user.uid);
                    final displayName = isOwnPost ? 'You' : postUserName;

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.green.shade400,
                          child: Text(
                            displayName.isNotEmpty
                                ? displayName[0].toUpperCase()
                                : '?',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        title: Text(
                          displayName,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            postMessage,
                            style: const TextStyle(fontSize: 15),
                          ),
                        ),
                        trailing: isOwnPost
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit,
                                        color: Colors.blue),
                                    onPressed: () =>
                                        _editPost(post.id, postMessage),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                    onPressed: () => _deletePost(post.id),
                                  ),
                                ],
                              )
                            : null,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
