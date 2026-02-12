import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hotel_management/screens/auth/login_home_screen.dart';
import 'package:hotel_management/utils/kroute.dart';
import '../../models/house_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:carousel_slider/carousel_slider.dart';

class HouseDetailScreen extends StatefulWidget {
  final HouseModel house;

  const HouseDetailScreen({super.key, required this.house});

  @override
  State<HouseDetailScreen> createState() => _HouseDetailScreenState();
}

class _HouseDetailScreenState extends State<HouseDetailScreen> {
  DateTime? startDate;
  DateTime? endDate;
  double totalPrice = 0;
  int _currentImage = 0;

  List<DateTimeRange> reservedDates = [];
  bool loadingReserved = true;

  static const primaryColor = Color(0xFF03B9AA);

  @override
  void initState() {
    super.initState();
    loadApprovedDates();
  }

  Widget _priceRow(
    String label,
    String value, {
    bool bold = false,
    Color? color,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            color: color,
          ),
        ),
      ],
    );
  }

  Future<void> loadApprovedDates() async {
    final snap = await FirebaseFirestore.instance
        .collection("houses")
        .doc(widget.house.id)
        .collection("reservations")
        .where("status", isEqualTo: "approved")
        .get();

    final ranges = <DateTimeRange>[];

    for (var doc in snap.docs) {
      final data = doc.data();
      ranges.add(
        DateTimeRange(
          start: (data["startDate"] as Timestamp).toDate(),
          end: (data["endDate"] as Timestamp).toDate(),
        ),
      );
    }

    setState(() {
      reservedDates = ranges;
      loadingReserved = false;
    });
  }

  bool isOverlapping(DateTimeRange request) {
    for (var booked in reservedDates) {
      if (request.start.isBefore(booked.end) &&
          request.end.isAfter(booked.start)) {
        return true;
      }
    }
    return false;
  }

  Future<void> pickDateRange() async {
    if (loadingReserved) return;

    final now = DateTime.now();
    final picker = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
      selectableDayPredicate: (day, start, end) {
        for (var booked in reservedDates) {
          if (!day.isBefore(booked.start) && !day.isAfter(booked.end)) {
            return false;
          }
        }
        return true;
      },
    );

    if (picker == null) return;

    if (isOverlapping(picker)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("These dates are already reserved."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      startDate = picker.start;
      endDate = picker.end;
      totalPrice =
          picker.end.difference(picker.start).inDays * widget.house.price;
    });
  }

  Future<void> reserve() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      showGuestPopup(context);
      return;
    }

    if (startDate == null || endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Choose reservation dates first")),
      );
      return;
    }

    await FirebaseFirestore.instance
        .collection("houses")
        .doc(widget.house.id)
        .collection("reservations")
        .add({
          "guestId": user.uid,
          "guestEmail": user.email,
          "status": "pending",
          "title": widget.house.title,
          "startDate": startDate,
          "endDate": endDate,
          "pricePerNight": widget.house.price,
          "totalAmount": totalPrice,
          "createdAt": FieldValue.serverTimestamp(),
        });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Reservation sent. Waiting approval."),
        backgroundColor: Colors.green,
      ),
    );
    Navigator.pop(context);
  }

  void showGuestPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Login Required"),
        content: const Text(
          "You must login to request a house or perform this action.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
            onPressed: () {
              Navigator.pop(context);
              KRoute.pushRemove(
                context: navigatorKey.currentContext!,
                page: const LoginScreen(),
              );
            },
            child: const Text("Login / Create Account"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final house = widget.house;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Text(house.title, style: const TextStyle(color: Colors.black)),
      ),
      bottomNavigationBar: _bottomBar(),
      body: loadingReserved
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                _imageCarousel(house),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        house.title,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "${house.price.toStringAsFixed(0)} DA / night",
                        style: const TextStyle(
                          fontSize: 20,
                          color: primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _card(
                        child: Text(
                          house.description,
                          style: const TextStyle(fontSize: 16, height: 1.5),
                        ),
                      ),
                      if (startDate != null && endDate != null) ...[
                        const SizedBox(height: 20),

                        _card(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Price details",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),

                              _priceRow(
                                "Nights",
                                "${endDate!.difference(startDate!).inDays} nights",
                              ),
                              const SizedBox(height: 6),

                              _priceRow(
                                "Price per night",
                                "${widget.house.price.toStringAsFixed(0)} DA",
                              ),

                              const Divider(height: 24),

                              _priceRow(
                                "Subtotal",
                                "${totalPrice.toStringAsFixed(0)} DA",
                                bold: true,
                              ),

                              const SizedBox(height: 6),

                              _priceRow(
                                "Rayhine (10%)",
                                "${(totalPrice * 0.1).toStringAsFixed(0)} DA",
                              ),

                              const Divider(height: 24),

                              _priceRow(
                                "Total",
                                "${(totalPrice * 1.1).toStringAsFixed(0)} DA",
                                bold: true,
                                color: primaryColor,
                              ),
                            ],
                          ),
                        ),
                      ],

                      if (house.features.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        const Text(
                          "What this place offers",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: house.features
                              .map(
                                (f) => Chip(
                                  label: Text(f),
                                  backgroundColor: primaryColor.withOpacity(
                                    0.1,
                                  ),
                                  labelStyle: const TextStyle(
                                    color: primaryColor,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                      if (reservedDates.isNotEmpty) ...[
                        const SizedBox(height: 30),
                        const Text(
                          "Unavailable dates",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...reservedDates.map(
                          (r) => Text(
                            "${r.start.toString().split(' ').first} → ${r.end.toString().split(' ').first}",
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  // Widget _imageCarousel(HouseModel house) {
  //   return CarouselSlider(
  //     options: CarouselOptions(height: 260, viewportFraction: 1),
  //     items: house.images.map((img) {
  //       return Image.network(img, width: double.infinity, fit: BoxFit.cover);
  //     }).toList(),
  //   );
  // }
  Widget _imageCarousel(HouseModel house) {
    final hasMultipleImages = house.images.length > 1;

    return Column(
      children: [
        CarouselSlider(
          options: CarouselOptions(
            height: 260,
            viewportFraction: 1,
            enableInfiniteScroll: hasMultipleImages,
            onPageChanged: hasMultipleImages
                ? (index, reason) {
                    setState(() {
                      _currentImage = index;
                    });
                  }
                : null,
          ),
          items: house.images.map((img) {
            return Image.network(
              img,
              width: double.infinity,
              fit: BoxFit.cover,
            );
          }).toList(),
        ),

        if (hasMultipleImages) ...[
          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: house.images.asMap().entries.map((entry) {
              final isActive = _currentImage == entry.key;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: isActive ? 10 : 8,
                height: isActive ? 10 : 8,
                decoration: BoxDecoration(
                  color: isActive ? primaryColor : Colors.grey.shade400,
                  shape: BoxShape.circle,
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(blurRadius: 12, color: Colors.black.withOpacity(0.05)),
        ],
      ),
      child: child,
    );
  }

  Widget _bottomBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(blurRadius: 10, color: Colors.black.withOpacity(0.1)),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: () {
          final user = FirebaseAuth.instance.currentUser;
          if (user == null) {
            showGuestPopup(context);
          } else {
            startDate == null ? pickDateRange() : reserve();
          }
        },
        child: Text(
          startDate == null ? "Select dates" : "Request reservation",
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
