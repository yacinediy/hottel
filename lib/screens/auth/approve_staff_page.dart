import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hotel_management/models/messages_model.dart';
import 'package:url_launcher/url_launcher.dart';

class ApproveStaffPage extends StatelessWidget {
  const ApproveStaffPage({super.key});

  // Open PDF URL
  void _openPdf(BuildContext context, String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        _showPdfErrorDialog(context);
      }
    } catch (_) {
      _showPdfErrorDialog(context);
    }
  }

  void _showPdfErrorDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("PDF Error"),
        content: const Text("Unable to open this PDF."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  Future<void> _approveRequest(String docId) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('staff_requests')
          .doc(docId)
          .get();
      if (!doc.exists) return;

      final userId = doc.data()?['userId'];
      if (userId == null) return;

      // Update status
      await FirebaseFirestore.instance
          .collection('staff_requests')
          .doc(docId)
          .update({'status': 'approved'});

      // Update user role
      await FirebaseFirestore.instance
          .collection('users')
          .doc('guests')
          .collection('guests')
          .doc(userId)
          .update({'role': 'staff'});

      await sendMessageToUser(
        email: userId,
        message: "Your request was approved!",
      );
    } catch (e) {
      debugPrint("Approve Error: $e");
    }
  }

  Future<void> _rejectRequest(String docId) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('staff_requests')
          .doc(docId)
          .get();
      if (!doc.exists) return;

      final userId = doc.data()?['userId'];
      if (userId == null) return;

      await FirebaseFirestore.instance
          .collection('staff_requests')
          .doc(docId)
          .update({'status': 'rejected'});
      await sendMessageToUser(
        email: userId,
        message:
            "Your staff request was reviewed but unfortunately rejected. You can try again later.",
      );
    } catch (e) {
      debugPrint("Reject Error: $e");
    }
  }

  Future<void> sendMessageToUser({
    required String email,
    required String message,
  }) async {
    final docRef = FirebaseFirestore.instance.collection('messages').doc();
    final msg = MessagesModel(
      id: docRef.id,
      userEmail: email,
      message: message,
      createdAt: DateTime.now(),
    );
    await docRef.set(msg.toMap());
  }

  Widget _imagePreview(BuildContext context, String? url, String label) {
    if (url == null || url.isEmpty) {
      return Column(
        children: [
          const Icon(Icons.image_not_supported, size: 50, color: Colors.grey),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.grey)),
        ],
      );
    }

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ImageViewerPage(imageUrl: url)),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              url,
              width: 120,
              height: 120,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const SizedBox(
                  width: 120,
                  height: 120,
                  child: Center(child: CircularProgressIndicator()),
                );
              },
              errorBuilder: (_, __, ___) => Container(
                width: 120,
                height: 120,
                color: Colors.grey.shade300,
                child: const Icon(Icons.broken_image, size: 40),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF03B9AA);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Approve Staff"),
        backgroundColor: primaryColor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Text(
              "Pending Staff Requests",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('staff_requests')
                    .where('status', isEqualTo: 'pending')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Text(
                        "No staff awaiting approval",
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 16,
                        ),
                      ),
                    );
                  }

                  final requests = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: requests.length,
                    itemBuilder: (context, index) {
                      final doc = requests[index];
                      final data = doc.data() as Map<String, dynamic>;

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                data['userId'] ?? 'Unknown User',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Colors.blue,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text("Phone: ${data['phone'] ?? '-'}"),
                              Text("Location: ${data['location'] ?? '-'}"),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  _imagePreview(
                                    context,
                                    data['idImageUrl'],
                                    "ID Image",
                                  ),
                                  _imagePreview(
                                    context,
                                    data['verificationImageUrl'],
                                    "Verification",
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                    ),
                                    onPressed: () => _approveRequest(doc.id),
                                    child: const Text("Approve"),
                                  ),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                    ),
                                    onPressed: () => _rejectRequest(doc.id),
                                    child: const Text("Reject"),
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
            ),
          ],
        ),
      ),
    );
  }
}

class ImageViewerPage extends StatelessWidget {
  final String imageUrl;
  const ImageViewerPage({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Image")),
      body: Center(
        child: InteractiveViewer(
          child: Image.network(
            imageUrl,
            fit: BoxFit.contain,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return const Center(child: CircularProgressIndicator());
            },
            errorBuilder: (_, __, ___) =>
                const Icon(Icons.broken_image, size: 80),
          ),
        ),
      ),
    );
  }
}
