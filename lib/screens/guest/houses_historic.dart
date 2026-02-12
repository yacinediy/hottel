import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hotel_management/providers/user_provider.dart';
import 'package:provider/provider.dart';
import '../../models/house_model.dart';

class BookingHistoryScreen extends StatefulWidget {
  const BookingHistoryScreen({super.key});

  @override
  State<BookingHistoryScreen> createState() => _BookingHistoryScreenState();
}

class _BookingHistoryScreenState extends State<BookingHistoryScreen> {
  static const Color primaryColor = Color(0xFF03B9AA);

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.user;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("Please login to see your booking history.")),
      );
    }

    final guestId = user.email;

    return Scaffold(
      backgroundColor: Colors.white,

      /// Airbnb-style AppBar
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: false,
        title: const Text(
          "My reservations",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('houses').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No booking history found."));
          }

          final houseDocs = snapshot.data!.docs;

          return FutureBuilder<Map<String, List<Map<String, dynamic>>>>(
            future: _getGuestReservationsGrouped(houseDocs, guestId),
            builder: (context, resSnapshot) {
              if (resSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final reservationsByStatus =
                  resSnapshot.data ??
                  {'approved': [], 'pending': [], 'rejected': []};

              if (reservationsByStatus.values.every((list) => list.isEmpty)) {
                return const Center(child: Text("No trips yet."));
              }

              return ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  _buildStatusSection(
                    title: "Approved",
                    reservations: reservationsByStatus['approved']!,
                    color: primaryColor,
                  ),
                  _buildStatusSection(
                    title: "Pending",
                    reservations: reservationsByStatus['pending']!,
                    color: Colors.orange,
                  ),
                  _buildStatusSection(
                    title: "Cancelled",
                    reservations: reservationsByStatus['rejected']!,
                    color: Colors.red,
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildStatusSection({
    required String title,
    required List<Map<String, dynamic>> reservations,
    required Color color,
  }) {
    if (reservations.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
          const SizedBox(height: 12),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: reservations.length,
            itemBuilder: (context, index) {
              final res = reservations[index];
              final house = res['house'] as HouseModel;
              final reservation = res['reservation'] as Map<String, dynamic>;

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    /// Image + info
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.horizontal(
                            left: Radius.circular(20),
                          ),
                          child: house.images.isNotEmpty
                              ? Image.network(
                                  house.images.first,
                                  width: 110,
                                  height: 110,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  width: 110,
                                  height: 110,
                                  color: Colors.grey.shade300,
                                  child: const Icon(Icons.home, size: 40),
                                ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  house.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  "${house.roomsCount} rooms",
                                  style: TextStyle(color: Colors.grey.shade600),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "${house.price.toStringAsFixed(0)} DA / night",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    /// Cancel button (pending + approved)
                    if (reservation['status'] == 'pending' ||
                        reservation['status'] == 'approved')
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.red),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.cancel),
                            label: const Text("Cancel reservation"),
                            onPressed: () => _cancelReservation(
                              context,
                              res['houseId'],
                              res['reservationId'],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _cancelReservation(
    BuildContext context,
    String houseId,
    String reservationId,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Cancel reservation"),
        content: const Text(
          "Are you sure you want to cancel this reservation?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("No"),
          ),
          TextButton(
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('houses')
                  .doc(houseId)
                  .collection('reservations')
                  .doc(reservationId)
                  .update({
                    'status': 'rejected',
                    'cancelledAt': FieldValue.serverTimestamp(),
                  });
              Navigator.pop(context, false);
            },
            child: const Text(
              "Yes, cancel",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  /// 🔒 Logic unchanged
  Future<Map<String, List<Map<String, dynamic>>>> _getGuestReservationsGrouped(
    List<QueryDocumentSnapshot> houseDocs,
    String guestId,
  ) async {
    Map<String, List<Map<String, dynamic>>> result = {
      'approved': [],
      'pending': [],
      'rejected': [],
    };

    for (var houseDoc in houseDocs) {
      final houseData = houseDoc.data() as Map<String, dynamic>;
      final house = HouseModel.fromMap(houseData, houseDoc.id);

      final reservationsSnap = await FirebaseFirestore.instance
          .collection('houses')
          .doc(houseDoc.id)
          .collection('reservations')
          .where('guestEmail', isEqualTo: guestId)
          .get();

      for (var resDoc in reservationsSnap.docs) {
        final status = resDoc.data()['status'] ?? 'pending';
        if (!result.containsKey(status)) {
          result[status] = [];
        }
        result[status]!.add({
          'house': house,
          'reservation': resDoc.data(),
          'reservationId': resDoc.id,
          'houseId': houseDoc.id,
        });
      }
    }

    return result;
  }
}
