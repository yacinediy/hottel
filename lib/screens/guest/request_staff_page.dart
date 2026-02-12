import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class RequestStaffPage extends StatefulWidget {
  const RequestStaffPage({super.key});

  @override
  State<RequestStaffPage> createState() => _RequestStaffPageState();
}

class _RequestStaffPageState extends State<RequestStaffPage> {
  File? idImage;
  File? verificationImage;
  bool isUploading = false;
  bool isPending = false;

  final TextEditingController locationController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  final picker = ImagePicker();

  static const primaryColor = Color(0xFF03B9AA);

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final request = await FirebaseFirestore.instance
        .collection("staff_requests")
        .doc(user.email)
        .get();

    if (request.exists) {
      final status = request.data()?["status"];
      isPending = status == "pending" || status == "approved";
    }

    setState(() {});
  }

  Future<void> _pickImage({required bool isId}) async {
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (picked != null) {
      setState(() {
        isId
            ? idImage = File(picked.path)
            : verificationImage = File(picked.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text(
          "Request to be Staff",
          style: TextStyle(color: Colors.black),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: isPending ? _buildPendingScreen() : _buildRequestForm(),
      ),
    );
  }

  // -------------------- PENDING --------------------
  Widget _buildPendingScreen() {
    return Center(
      child: _card(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.hourglass_top, size: 90, color: Colors.orange),
            SizedBox(height: 20),
            Text(
              "Your request is pending",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            Text(
              "Our team will review your request shortly.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------- FORM --------------------
  Widget _buildRequestForm() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Become a Host",
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            "Verify your identity and property to continue.",
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 24),

          _uploadTile(
            title: "Government ID",
            subtitle: "Upload face + card",
            image: idImage,
            onTap: () => _pickImage(isId: true),
          ),
          const SizedBox(height: 16),
          _uploadTile(
            title: "Property / Business Proof",
            subtitle: "Ownership or verification document",
            image: verificationImage,
            onTap: () => _pickImage(isId: false),
          ),

          const SizedBox(height: 30),
          _inputLabel("Phone number"),
          _textField(
            controller: phoneController,
            hint: "e.g. +213 555 123 456",
            keyboard: TextInputType.phone,
          ),

          const SizedBox(height: 20),
          _inputLabel("Location"),
          _textField(
            controller: locationController,
            hint: "City, region or address",
          ),

          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: isUploading ? null : _submitRequest,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              minimumSize: const Size(double.infinity, 55),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: isUploading
                ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    "Submit Request",
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
          ),
        ],
      ),
    );
  }

  // -------------------- COMPONENTS --------------------
  Widget _uploadTile({
    required String title,
    required String subtitle,
    required File? image,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: _card(
        child: Row(
          children: [
            Container(
              height: 64,
              width: 64,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: primaryColor.withOpacity(0.1),
              ),
              child: image != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(image, fit: BoxFit.cover),
                    )
                  : const Icon(
                      Icons.add_a_photo,
                      color: primaryColor,
                      size: 30,
                    ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    image != null ? image.path.split('/').last : subtitle,
                    style: const TextStyle(color: Colors.black54),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _inputLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
  );

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboard = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(blurRadius: 12, color: Colors.black.withOpacity(0.05)),
        ],
      ),
      child: child,
    );
  }

  // -------------------- SUBMIT --------------------
  void _toast(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _submitRequest() async {
    if (idImage == null) return _toast("Upload your ID image");
    if (verificationImage == null) {
      return _toast("Upload verification image");
    }
    if (phoneController.text.isEmpty) {
      return _toast("Enter your phone number");
    }
    if (locationController.text.isEmpty) {
      return _toast("Enter your location");
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return _toast("Please login first");

    try {
      setState(() => isUploading = true);
      final uid = user.email;

      final idRef = FirebaseStorage.instance.ref(
        'staff_requests/$uid/id_image.jpg',
      );
      await idRef.putFile(idImage!);
      final idUrl = await idRef.getDownloadURL();

      final verRef = FirebaseStorage.instance.ref(
        'staff_requests/$uid/verification_image.jpg',
      );
      await verRef.putFile(verificationImage!);
      final verUrl = await verRef.getDownloadURL();

      await FirebaseFirestore.instance
          .collection('staff_requests')
          .doc(uid)
          .set({
            "userId": uid,
            "phone": phoneController.text,
            "location": locationController.text,
            "idImageUrl": idUrl,
            "verificationImageUrl": verUrl,
            "status": "pending",
            "createdAt": FieldValue.serverTimestamp(),
          });

      setState(() => isPending = true);
      _toast("Request submitted successfully");
      Navigator.pop(context);
    } catch (e) {
      _toast("Error: $e");
    } finally {
      setState(() => isUploading = false);
    }
  }
}
