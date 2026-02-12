import 'package:flutter/material.dart';
import 'package:hotel_management/screens/house/reservation_approval_screen.dart';
import 'package:provider/provider.dart';
import '../../providers/house_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MyHousesPage extends StatelessWidget {
  const MyHousesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final primaryColor = Color(0xFF03B9AA);

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text(
          "My Houses",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: primaryColor,
      ),
      body: FutureBuilder(
        future: Provider.of<HouseProvider>(
          context,
          listen: false,
        ).loadMyHouses(user!.email ?? user.uid),
        builder: (context, snapshot) {
          var houses = Provider.of<HouseProvider>(context).myHouses;

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (houses.isEmpty) {
            return Center(
              child: Text(
                "No houses yet.\nCreate your first one!",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: houses.length,
            itemBuilder: (_, i) {
              final h = houses[i];

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ===== HOUSE IMAGE =====
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                      child: h.images.isNotEmpty
                          ? Image.network(
                              h.images.first,
                              width: double.infinity,
                              height: 180,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              height: 180,
                              width: double.infinity,
                              color: Colors.grey.shade300,
                              child: const Icon(
                                Icons.home,
                                size: 80,
                                color: Colors.grey,
                              ),
                            ),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ===== TITLE =====
                          Text(
                            h.title,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),

                          // ===== ROOMS + PRICE =====
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.meeting_room, color: primaryColor),
                                  const SizedBox(width: 6),
                                  Text(
                                    "${h.roomsCount} rooms",
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                  const SizedBox(width: 12),
                                  Row(
                                    children: [
                                      Icon(Icons.group, color: primaryColor),
                                      const SizedBox(width: 4),
                                      Text("${h.capacity ?? '-'} guests"),
                                    ],
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                  horizontal: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  "${h.price.toStringAsFixed(0)} DA",
                                  style: TextStyle(
                                    color: Colors.green.shade800,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // ===== DESCRIPTION =====
                          Text(
                            h.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: Colors.grey.shade700),
                          ),

                          const SizedBox(height: 12),

                          // ===== FEATURES =====
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: h.features
                                .map(
                                  (f) => Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                      horizontal: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: primaryColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      f,
                                      style: TextStyle(
                                        color: primaryColor,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),

                          const SizedBox(height: 12),

                          // ===== BUTTONS =====
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          ReservationsApprovalScreen(
                                            houseId: h.id,
                                          ),
                                    ),
                                  );
                                },
                                icon: Icon(
                                  Icons.arrow_drop_down_circle,
                                  color: Colors.green,
                                ),
                                label: const Text("View"),
                              ),
                              const SizedBox(width: 10),
                              TextButton.icon(
                                onPressed: () {
                                  Provider.of<HouseProvider>(
                                    context,
                                    listen: false,
                                  ).deleteHouse(h.id, user.uid);
                                },
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                label: const Text("Delete"),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
