import 'package:flutter/material.dart';
import 'package:hotel_management_web/core/config/theme_config.dart';
import 'package:hotel_management_web/core/utils/responsive.dart';
import 'package:hotel_management_web/presentation/widgets/sidebar/web_sidebar.dart';
import 'package:hotel_management_web/presentation/widgets/navbar/web_navbar.dart';
import 'package:fl_chart/fl_chart.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  bool _isSidebarCollapsed = false;
  String _currentRoute = '/admin/overview';

  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;

    return Scaffold(
      drawer: isMobile ? _buildMobileDrawer() : null,
      body: Row(
        children: [
          // Desktop Sidebar
          if (!isMobile)
            WebSidebar(
              collapsed: _isSidebarCollapsed,
              onToggleCollapse: () => setState(() => _isSidebarCollapsed = !_isSidebarCollapsed),
              currentRoute: _currentRoute,
              items: [
                SidebarItem.header('Main Menu'),
                SidebarItem(label: 'Overview', icon: Icons.dashboard, route: '/admin/overview'),
                SidebarItem(label: 'Bookings', icon: Icons.book_online, route: '/admin/bookings', badge: '12'),
                SidebarItem(label: 'Rooms', icon: Icons.hotel, route: '/admin/rooms'),
                SidebarItem.divider(),
                SidebarItem.header('Management'),
                SidebarItem(label: 'Users', icon: Icons.people, route: '/admin/users'),
                SidebarItem(label: 'Staff', icon: Icons.badge, route: '/admin/staff'),
                SidebarItem(label: 'Revenue', icon: Icons.analytics, route: '/admin/revenue'),
                SidebarItem.divider(),
                SidebarItem(label: 'Support', icon: Icons.support_agent, route: '/admin/support'),
              ],
            ),

          // Main Content
          Expanded(
            child: Column(
              children: [
                WebNavbar(
                  showLogo: isMobile,
                  actions: [
                    IconButton(icon: const Icon(Icons.notifications_none), onPressed: () {}),
                    const SizedBox(width: 8),
                    _buildUserAvatar(),
                    const SizedBox(width: 16),
                  ],
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(context.padding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 32),
                        _buildStatsGrid(),
                        const SizedBox(height: 32),
                        _buildChartsSection(),
                        const SizedBox(height: 32),
                        _buildRecentBookinsTable(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileDrawer() {
    return Drawer(
      child: WebSidebar(
        collapsed: false,
        items: [
          SidebarItem(label: 'Overview', icon: Icons.dashboard, route: '/admin/overview'),
          SidebarItem(label: 'Bookings', icon: Icons.book_online, route: '/admin/bookings'),
        ],
      ),
    );
  }

  Widget _buildUserAvatar() {
    return Row(
      children: [
        if (!context.isMobile)
          const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('Admin Profile', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              Text('Super Admin', style: TextStyle(color: AppColors.gray500, fontSize: 11)),
            ],
          ),
        const SizedBox(width: 12),
        const CircleAvatar(
          radius: 18,
          backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=admin'),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dashboard Overview', style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 4),
            Text('Welcome back! Here is what is happening today.', style: TextStyle(color: AppColors.gray600)),
          ],
        ),
        ElevatedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.add),
          label: const Text('New Booking'),
        ),
      ],
    );
  }

  Widget _buildStatsGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = Responsive.getGridColumns(context);
        return Wrap(
          spacing: 24,
          runSpacing: 24,
          children: [
            _StatCard(title: 'Total Revenue', value: '\$24,500', icon: Icons.attach_money, trend: '+12.5%', isPositive: true),
            _StatCard(title: 'Active Bookings', value: '1,240', icon: Icons.book_online, trend: '+5.2%', isPositive: true),
            _StatCard(title: 'Occupancy Rate', value: '85%', icon: Icons.hotel, trend: '-2.4%', isPositive: false),
            _StatCard(title: 'New Guests', value: '142', icon: Icons.people, trend: '+8.1%', isPositive: true),
          ].map((card) => SizedBox(width: (constraints.maxWidth / columns) - 18, child: card)).toList(),
        );
      },
    );
  }

  Widget _buildChartsSection() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 2, child: _buildRevenueChart()),
        if (!context.isMobile) const SizedBox(width: 24),
        if (!context.isMobile) Expanded(flex: 1, child: _buildOccupancyPieChart()),
      ],
    );
  }

  Widget _buildRevenueChart() {
    return Container(
      height: 400,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadow.small,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Revenue Analytics', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 40),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: false),
                titlesData: FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: [
                      const FlSpot(0, 3),
                      const FlSpot(2, 4),
                      const FlSpot(4, 3.5),
                      const FlSpot(6, 5),
                      const FlSpot(8, 4),
                      const FlSpot(10, 6),
                    ],
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: 4,
                    isStrokeCapRound: true,
                    dotData: FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.primary.withOpacity(0.1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOccupancyPieChart() {
    return Container(
      height: 400,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadow.small,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Room Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 40),
          Expanded(
            child: PieChart(
              PieChartData(
                sectionsSpace: 0,
                centerSpaceRadius: 60,
                sections: [
                  PieChartSectionData(color: AppColors.primary, value: 65, title: 'Occupied', radius: 25, titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                  PieChartSectionData(color: AppColors.success, value: 25, title: 'Available', radius: 25, titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                  PieChartSectionData(color: AppColors.error, value: 10, title: 'Maintenance', radius: 25, titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentBookinsTable() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadow.small,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Recent Bookings', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              TextButton(onPressed: () {}, child: const Text('View All')),
            ],
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Guest')),
                DataColumn(label: Text('Room')),
                DataColumn(label: Text('Check In')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('Actions')),
              ],
              rows: List.generate(5, (index) => DataRow(
                cells: [
                  DataCell(Row(children: [
                    CircleAvatar(radius: 12, backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=$index')),
                    const SizedBox(width: 8),
                    const Text('John Doe'),
                  ])),
                  const DataCell(Text('Deluxe Room 302')),
                  const DataCell(Text('Oct 12, 2026')),
                  DataCell(Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                    child: const Text('Confirmed', style: TextStyle(color: AppColors.success, fontSize: 12, fontWeight: FontWeight.bold)),
                  )),
                  DataCell(IconButton(icon: const Icon(Icons.more_vert), onPressed: () {})),
                ],
              )),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final String trend;
  final bool isPositive;

  const _StatCard({required this.title, required this.value, required this.icon, required this.trend, required this.isPositive});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadow.small,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: AppColors.primary),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: (isPositive ? AppColors.success : AppColors.error).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Text(trend, style: TextStyle(color: isPositive ? AppColors.success : AppColors.error, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(title, style: TextStyle(color: AppColors.gray600, fontSize: 14)),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
