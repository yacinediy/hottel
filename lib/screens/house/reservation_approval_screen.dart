import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hotel_management/models/messages_model.dart';

class ReservationsApprovalScreen extends StatefulWidget {
  final String houseId;

  const ReservationsApprovalScreen({super.key, required this.houseId});

  @override
  State<ReservationsApprovalScreen> createState() =>
      _ReservationsApprovalScreenState();
}

class _ReservationsApprovalScreenState extends State<ReservationsApprovalScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  static const primaryColor = Color(0xFF03B9AA);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  // ================= LOGIC UNCHANGED =================
  Future<void> updateStatus(String id, String status) async {
    String message;
    final reservationDoc = await FirebaseFirestore.instance
        .collection("houses")
        .doc(widget.houseId)
        .collection("reservations")
        .doc(id)
        .get();
    final userId = reservationDoc.data()?['guestEmail'];

    if (status == "approved") {
      message =
          "Your reservation has been approved. Thank you for choosing our service!";
    } else if (status == "rejected") {
      message =
          "Unfortunately, your reservation has been rejected. You can try again or contact support.";
    } else {
      message = "Your reservation status has been updated: $status";
    }

    await sendMessageToUser(email: userId, message: message);
    await FirebaseFirestore.instance
        .collection("houses")
        .doc(widget.houseId)
        .collection("reservations")
        .doc(id)
        .update({"status": status});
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
  // ==================================================

  Widget _buildReservationList(String status) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("houses")
          .doc(widget.houseId)
          .collection("reservations")
          .where("status", isEqualTo: status)
          .snapshots(),
      builder: (_, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snap.data!.docs;

        if (docs.isEmpty) {
          return Center(
            child: Text(
              status == "pending"
                  ? "No pending reservations"
                  : "No approved reservations",
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (_, i) {
            final data = docs[i].data() as Map<String, dynamic>;

            return Container(
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 12,
                    color: Colors.black.withOpacity(0.06),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ---- TITLE ----
                    Text(
                      data["title"] ?? "Reservation",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // ---- DETAILS ----
                    _infoRow(Icons.person_outline, "Guest", data["guestId"]),
                    _infoRow(
                      Icons.calendar_today_outlined,
                      "From",
                      data["startDate"].toDate().toString(),
                    ),
                    _infoRow(
                      Icons.calendar_month_outlined,
                      "To",
                      data["endDate"].toDate().toString(),
                    ),
                    _infoRow(
                      Icons.payments_outlined,
                      "Amount",
                      "${data["totalAmount"] ?? 0} DA",
                    ),

                    const SizedBox(height: 14),

                    // ---- ACTIONS (PENDING ONLY) ----
                    if (status == "pending")
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () =>
                                updateStatus(docs[i].id, "rejected"),
                            icon: const Icon(Icons.close),
                            label: const Text("Reject"),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.red),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton.icon(
                            onPressed: () =>
                                updateStatus(docs[i].id, "approved"),
                            icon: const Icon(Icons.check),
                            label: const Text("Approve"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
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
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: primaryColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              "$label: $value",
              style: TextStyle(color: Colors.grey.shade700),
            ),
          ),
        ],
      ),
    );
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
          "Reservations",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),

        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(30),
            ),
            child: TabBar(
              controller: _tabController,
              indicatorSize: TabBarIndicatorSize.tab,
              indicator: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.circular(30),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: Colors.black,
              tabs: const [
                Tab(text: "Pending"),
                Tab(text: "Approved"),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildReservationList("pending"),
          _buildReservationList("approved"),
        ],
      ),
    );
  }
}
