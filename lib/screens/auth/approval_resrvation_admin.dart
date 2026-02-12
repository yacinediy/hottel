import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hotel_management/models/messages_model.dart';

class ApprovedReservationsAdminPage extends StatefulWidget {
  const ApprovedReservationsAdminPage({super.key});

  @override
  State<ApprovedReservationsAdminPage> createState() =>
      _ApprovedReservationsAdminPageState();
}

class _ApprovedReservationsAdminPageState
    extends State<ApprovedReservationsAdminPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ===================== USERS CONTACTS =====================
  Future<Map<String, String>> _getUserContacts(
    String staffId,
    String guestId,
  ) async {
    final staffDoc = await _firestore
        .collection('users')
        .doc('guests')
        .collection('guests')
        .doc(staffId)
        .get();

    final guestDoc = await _firestore
        .collection('users')
        .doc('guests')
        .collection('guests')
        .doc(guestId)
        .get();

    return {
      'staffPhone': staffDoc.data()?['phone'] ?? 'N/A',
      'staffEmail': staffDoc.data()?['email'] ?? 'N/A',
      'guestPhone': guestDoc.data()?['phone'] ?? 'N/A',
      'guestEmail': guestDoc.data()?['email'] ?? 'N/A',
    };
  }

  // ===================== CANCEL + NOTIFY =====================
  Future<void> _cancelReservation({
    required String houseId,
    required String reservationId,
    required String guestEmail,
    required String staffEmail,
  }) async {
    await _firestore
        .collection('houses')
        .doc(houseId)
        .collection('reservations')
        .doc(reservationId)
        .update({'status': 'canceled'});

    await sendMessageToUser(
      email: guestEmail,
      message: 'Your reservation has been canceled by the admin.',
    );

    await sendMessageToUser(
      email: staffEmail,
      message: 'A reservation for your house has been canceled by the admin.',
    );
  }

  Future<void> sendMessageToUser({
    required String email,
    required String message,
  }) async {
    final docRef = FirebaseFirestore.instance
        .collection('messages')
        .doc(); // auto ID

    final msg = MessagesModel(
      id: docRef.id,
      userEmail: email,
      message: message,
      createdAt: DateTime.now(),
    );

    await docRef.set(msg.toMap());
  }

  // ===================== UI =====================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Approved Reservations"),
        backgroundColor: const Color(0xFF03B9AA),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('houses').snapshots(),
        builder: (context, houseSnap) {
          if (!houseSnap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final houses = houseSnap.data!.docs;

          if (houses.isEmpty) {
            return const Center(child: Text("No houses available."));
          }

          return ListView.builder(
            itemCount: houses.length,
            itemBuilder: (context, index) {
              final houseDoc = houses[index];
              final houseData = houseDoc.data() as Map<String, dynamic>;
              final houseId = houseDoc.id;
              final staffId = houseData['ownerId'] ?? '';
              final houseTitle = houseData['title'] ?? '';
              final List images = houseData['images'] ?? [];

              return StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection('houses')
                    .doc(houseId)
                    .collection('reservations')
                    .where('status', isEqualTo: 'approved')
                    .snapshots(),
                builder: (context, resSnap) {
                  if (!resSnap.hasData || resSnap.data!.docs.isEmpty) {
                    return const SizedBox();
                  }

                  final reservations = resSnap.data!.docs;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ================= HOUSE TITLE =================
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          houseTitle,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF03B9AA),
                          ),
                        ),
                      ),

                      // ================= HOUSE IMAGE =================
                      if (images.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              images.first,
                              height: 180,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                height: 180,
                                color: Colors.grey.shade300,
                                child: const Icon(Icons.home, size: 50),
                              ),
                            ),
                          ),
                        ),

                      const SizedBox(height: 8),

                      // ================= RESERVATIONS =================
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: reservations.length,
                        itemBuilder: (context, i) {
                          final resDoc = reservations[i];
                          final resData = resDoc.data() as Map<String, dynamic>;

                          final guestId = resData['guestId'];
                          final startDate = (resData['startDate'] as Timestamp)
                              .toDate();
                          final endDate = (resData['endDate'] as Timestamp)
                              .toDate();
                          final totalAmount = resData['totalAmount'] ?? 0;

                          return FutureBuilder<Map<String, String>>(
                            future: _getUserContacts(staffId, guestId),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData) {
                                return const Padding(
                                  padding: EdgeInsets.all(16),
                                  child: CircularProgressIndicator(),
                                );
                              }

                              final c = snapshot.data!;

                              return Card(
                                margin: const EdgeInsets.all(12),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        resData['title'] ?? '',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        "Guest Phone: ${c['guestPhone']}\n"
                                        "Guest Email: ${c['guestEmail']}\n"
                                        "Staff Phone: ${c['staffPhone']}\n"
                                        "Staff Email: ${c['staffEmail']}",
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        "From: ${startDate.toString().split(' ')[0]}",
                                      ),
                                      Text(
                                        "To: ${endDate.toString().split(' ')[0]}",
                                      ),
                                      Text("Total: $totalAmount DA"),
                                      const SizedBox(height: 10),

                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: ElevatedButton.icon(
                                          icon: const Icon(Icons.cancel),
                                          label: const Text("Cancel"),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.red,
                                          ),
                                          onPressed: () async {
                                            final ok = await showDialog<bool>(
                                              context: context,
                                              builder: (_) => AlertDialog(
                                                title: const Text(
                                                  "Cancel reservation",
                                                ),
                                                content: const Text(
                                                  "Are you sure?",
                                                ),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () =>
                                                        Navigator.pop(
                                                          context,
                                                          false,
                                                        ),
                                                    child: const Text("No"),
                                                  ),
                                                  ElevatedButton(
                                                    onPressed: () =>
                                                        Navigator.pop(
                                                          context,
                                                          true,
                                                        ),
                                                    child: const Text("Yes"),
                                                  ),
                                                ],
                                              ),
                                            );

                                            if (ok == true) {
                                              await _cancelReservation(
                                                houseId: houseId,
                                                reservationId: resDoc.id,
                                                guestEmail: c['guestEmail']!,
                                                staffEmail: c['staffEmail']!,
                                              );
                                            }
                                          },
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
                      const Divider(thickness: 1),
                    ],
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
