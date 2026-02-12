import 'package:flutter/material.dart';
import 'package:hotel_management_web/core/config/theme_config.dart';
import 'package:hotel_management_web/core/utils/responsive.dart';
import 'package:hotel_management_web/presentation/widgets/navbar/web_navbar.dart';

class GuestDashboardPage extends StatelessWidget {
  const GuestDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          WebNavbar(
            items: [
              NavbarItem(label: 'Explore Rooms', onTap: () {}),
              NavbarItem(label: 'My Bookings', onTap: () {}),
              NavbarItem(label: 'Special Offers', onTap: () {}),
            ],
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: context.isMobile ? 20 : 80,
                vertical: 40,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildWelcomeSection(context),
                  const SizedBox(height: 40),
                  _buildFeaturedRooms(context),
                  const SizedBox(height: 40),
                  _buildMyActiveBookings(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeSection(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: AppColors.primaryGradient),
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppShadow.medium,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Welcome back, Alex!',
            style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            'Ready for your next luxury stay? We have exclusive offers for you.',
            style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 18),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: Colors.white),
            child: const Text('Book a Room Now'),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedRooms(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Featured Rooms', style: Theme.of(context).textTheme.displaySmall),
            TextButton(onPressed: () {}, child: const Text('See All')),
          ],
        ),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = Responsive.getGridColumns(context);
            return Wrap(
              spacing: 24,
              runSpacing: 24,
              children: List.generate(3, (index) => _RoomCard(index: index))
                  .map((card) => SizedBox(width: (constraints.maxWidth / columns) - 18, child: card))
                  .toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildMyActiveBookings(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppShadow.small,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Your Current Booking', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  image: const DecorationImage(
                    image: NetworkImage('https://images.unsplash.com/photo-1566073771259-6a8506099945'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Presidential Suite - Rayhine Hotel', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('Check-in: Oct 20 - Check-out: Oct 25', style: TextStyle(color: AppColors.gray600)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _BookingTag(label: 'Confirmed', color: AppColors.success),
                        const SizedBox(width: 12),
                        _BookingTag(label: 'Premium Service', color: AppColors.info),
                      ],
                    ),
                  ],
                ),
              ),
              if (!context.isMobile)
                ElevatedButton(onPressed: () {}, child: const Text('Manage Booking')),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoomCard extends StatelessWidget {
  final int index;
  const _RoomCard({required this.index});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.network(
            'https://images.unsplash.com/photo-1590490360182-c33d57733427',
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Deluxe Ocean View', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('\$250 / night', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.wifi, size: 16, color: AppColors.gray500),
                    const SizedBox(width: 4),
                    const Text('Free Wifi', style: TextStyle(fontSize: 12, color: AppColors.gray500)),
                    const Spacer(),
                    const Icon(Icons.star, size: 16, color: AppColors.accent),
                    const SizedBox(width: 4),
                    const Text('4.9', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingTag extends StatelessWidget {
  final String label;
  final Color color;
  const _BookingTag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }
}
