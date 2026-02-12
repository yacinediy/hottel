import 'package:flutter/material.dart';
import 'package:hotel_management/constant/kenums.dart';
import 'package:hotel_management/models/room_model.dart';
import 'package:hotel_management/providers/user_provider.dart';
import 'package:hotel_management/services/booking_service.dart';
import 'package:hotel_management/services/guests_service.dart';
import 'package:provider/provider.dart';

class BookingListScreen extends StatefulWidget {
  final String userEmail;

  const BookingListScreen({super.key, required this.userEmail});

  @override
  BookingListScreenState createState() => BookingListScreenState();
}

class BookingListScreenState extends State<BookingListScreen> {
  late Future<List<RoomModel>> _currentBookings;
  late Future<List<RoomModel>> _historyBookings;

  @override
  void initState() {
    super.initState();
    final bookingService = BookingService();
    _currentBookings = bookingService.fetchCurrentBookings(widget.userEmail);
    _historyBookings = bookingService.fetchHistoryBookings(widget.userEmail);
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = const Color(0xFF03B9AA);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: themeColor,
        title: const Text(
          'Your Bookings',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder(
        future: Future.wait([_currentBookings, _historyBookings]),
        builder: (context, AsyncSnapshot<List<List<RoomModel>>> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Error fetching bookings.'));
          }

          final currentBookings = snapshot.data![0];
          final historyBookings = snapshot.data![1];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle('Current Bookings', themeColor),
                if (currentBookings.isEmpty)
                  const Center(child: Text('No current bookings.'))
                else
                  ...currentBookings
                      .map(
                        (booking) => BookingCard(
                          booking: booking,
                          guestMail: widget.userEmail,
                        ),
                      )
                      .toList(),

                const SizedBox(height: 20),
                _buildSectionTitle('Booking History', themeColor),
                if (historyBookings.isEmpty)
                  const Center(child: Text('No booking history.'))
                else
                  ...historyBookings
                      .map(
                        (booking) => BookingCard(
                          booking: booking,
                          guestMail: widget.userEmail,
                          isHistory: true,
                        ),
                      )
                      .toList(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color color) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: color.withOpacity(0.3), width: 2),
        ),
      ),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}

class BookingCard extends StatelessWidget {
  final RoomModel booking;
  final String guestMail;
  final bool isHistory;

  const BookingCard({
    super.key,
    required this.booking,
    required this.guestMail,
    this.isHistory = false,
  });

  @override
  Widget build(BuildContext context) {
    final currentUser = Provider.of<UserProvider>(context).user;
    final themeColor = const Color(0xFF03B9AA);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: themeColor.withOpacity(0.2),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        title: Text(
          '${booking.type} - \$${booking.price}',
          style: TextStyle(fontWeight: FontWeight.bold, color: themeColor),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Amenities: ${booking.amenities.join(', ')}'),
              const SizedBox(height: 4),
              Text(
                'Check-in: ${booking.checkInDate?.toLocal().toString().split(' ')[0]}',
                style: const TextStyle(fontSize: 13, color: Colors.black54),
              ),
              Text(
                'Check-out: ${booking.checkOutDate?.toLocal().toString().split(' ')[0]}',
                style: const TextStyle(fontSize: 13, color: Colors.black54),
              ),
            ],
          ),
        ),
        trailing: currentUser?.role == KEnumUserRole.staff.name && !isHistory
            ? ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () async {
                  await _checkOutGuest(guestMail, booking);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Guest checked out successfully'),
                    ),
                  );
                },
                child: const Text(
                  'Checkout',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              )
            : null,
      ),
    );
  }

  _checkOutGuest(String guestDetails, RoomModel roomDetails) async {
    await GuestsService.checkoutGuest(
      guestMail: guestDetails,
      roomDetails: roomDetails,
    );
  }
}
