import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../providers/house_provider.dart';
import '../../models/house_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CreateHousePage extends StatefulWidget {
  const CreateHousePage({super.key});

  @override
  State<CreateHousePage> createState() => _CreateHousePageState();
}

class _CreateHousePageState extends State<CreateHousePage> {
  final title = TextEditingController();
  final desc = TextEditingController();
  final rooms = TextEditingController();
  final price = TextEditingController();
  final location = TextEditingController();
  final capacity = TextEditingController();

  bool uploading = false;

  static const primaryColor = Color(0xFF03B9AA);

  Map<String, bool> featureToggles = {
    "Kitchen": false,
    "Wifi": false,
    "Parking": false,
    "TV": false,
    "Family Friendly": false,
  };

  List<File> selectedImages = [];
  final picker = ImagePicker();

  Future pickImages() async {
    final picked = await picker.pickMultiImage(imageQuality: 70);
    if (picked != null) {
      setState(() {
        selectedImages.addAll(picked.map((e) => File(e.path)));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text(
          "Create listing",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle("Basic information"),
            _card(
              child: Column(
                children: [
                  _textField(title, "House title", Icons.home),
                  _textField(desc, "Description", Icons.description),
                  Row(
                    children: [
                      Expanded(
                        child: _textField(
                          rooms,
                          "Rooms",
                          Icons.meeting_room,
                          isNumber: true,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _textField(
                          capacity,
                          "Capacity",
                          Icons.group,
                          isNumber: true,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _textField(
                          price,
                          "Price / night (DA)",
                          Icons.payments,
                          isNumber: true,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _textField(
                          location,
                          "Location",
                          Icons.location_on,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            _sectionTitle("Photos"),
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OutlinedButton.icon(
                    onPressed: pickImages,
                    icon: const Icon(Icons.add_photo_alternate),
                    label: const Text("Add photos"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primaryColor,
                      side: const BorderSide(color: primaryColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  selectedImages.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Center(
                            child: Text(
                              "No photos added yet",
                              style: TextStyle(color: Colors.black54),
                            ),
                          ),
                        )
                      : GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 8,
                              ),
                          itemCount: selectedImages.length,
                          itemBuilder: (_, i) {
                            return Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.file(
                                    selectedImages[i],
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: double.infinity,
                                  ),
                                ),
                                Positioned(
                                  top: 6,
                                  right: 6,
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        selectedImages.removeAt(i);
                                      });
                                    },
                                    child: Container(
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.black54,
                                      ),
                                      padding: const EdgeInsets.all(4),
                                      child: const Icon(
                                        Icons.close,
                                        size: 14,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            _sectionTitle("Amenities"),
            _card(
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: featureToggles.keys.map((feature) {
                  final selected = featureToggles[feature]!;
                  return ChoiceChip(
                    label: Text(feature),
                    selected: selected,
                    selectedColor: primaryColor.withOpacity(0.15),
                    labelStyle: TextStyle(
                      color: selected ? primaryColor : Colors.black,
                      fontWeight: selected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                    onSelected: (val) {
                      setState(() {
                        featureToggles[feature] = val;
                      });
                    },
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: uploading
                    ? null
                    : () async {
                        final user = FirebaseAuth.instance.currentUser;
                        if (user == null) return;

                        setState(() => uploading = true);

                        try {
                          List<String> uploadedImageUrls = [];
                          final storage = FirebaseStorage.instance;

                          for (var img in selectedImages) {
                            final ref = storage.ref().child(
                              'house_images/${DateTime.now().millisecondsSinceEpoch}_${img.path.split('/').last}',
                            );
                            await ref.putFile(img);
                            uploadedImageUrls.add(await ref.getDownloadURL());
                          }

                          final house = HouseModel(
                            id: "",
                            ownerId: user.email ?? user.uid,
                            title: title.text.trim(),
                            description: desc.text.trim(),
                            roomsCount: int.parse(rooms.text),
                            images: uploadedImageUrls,
                            features: featureToggles.entries
                                .where((e) => e.value)
                                .map((e) => e.key)
                                .toList(),
                            price: double.parse(price.text),
                            createdAt: DateTime.now(),
                            capacity: int.tryParse(capacity.text),
                            localisation: location.text.trim(),
                          );

                          await Provider.of<HouseProvider>(
                            context,
                            listen: false,
                          ).createHouse(house);

                          Navigator.pop(context);
                        } catch (e) {
                          debugPrint("Error creating house: $e");
                        } finally {
                          setState(() => uploading = false);
                        }
                      },
                child: Text(
                  uploading ? "Publishing..." : "Publish listing",
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- UI HELPERS ----------------

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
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

  Widget _textField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool isNumber = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: primaryColor),
          filled: true,
          fillColor: Colors.grey.shade50,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: primaryColor, width: 2),
          ),
        ),
      ),
    );
  }
}
