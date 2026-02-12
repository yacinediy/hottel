import 'package:flutter/material.dart';
import 'package:hotel_management_web/core/config/theme_config.dart';
import 'package:hotel_management_web/core/utils/responsive.dart';
import 'package:hotel_management_web/presentation/widgets/navbar/web_navbar.dart';

/// Modern SaaS Landing Page
class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final ScrollController _scrollController = ScrollController();
  bool _isScrolled = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.offset > 50 && !_isScrolled) {
        setState(() => _isScrolled = true);
      } else if (_scrollController.offset <= 50 && _isScrolled) {
        setState(() => _isScrolled = false);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Main Content
          SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              children: [
                _HeroSection(),
                _FeaturesSection(),
                _StatsSection(),
                _TestimonialsSection(),
                _CTASection(),
                _FooterSection(),
              ],
            ),
          ),

          // Navbar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: WebNavbar(
              transparent: !_isScrolled,
              items: [
                NavbarItem(label: 'Features', onTap: () {}),
                NavbarItem(label: 'Pricing', onTap: () {}),
                NavbarItem(label: 'About', onTap: () {}),
                NavbarItem(label: 'Contact', onTap: () {}),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Hero Section with Gradient Background
class _HeroSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;

    return Container(
      height: isMobile ? 700 : 800,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            AppColors.primary.withOpacity(0.8),
            AppColors.primaryDark,
          ],
        ),
      ),
      child: Stack(
        children: [
          // Animated Background Pattern
          Positioned.fill(
            child: Opacity(
              opacity: 0.1,
              child: GridPaper(
                color: Colors.white,
                divisions: 1,
                subdivisions: 8,
              ),
            ),
          ),

          // Content
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 20 : 80,
                vertical: 100,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.auto_awesome, color: Colors.white, size: 16),
                        SizedBox(width: 8),
                        Text(
                          'Modern Hotel Management Platform',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Main Headline
                  Text(
                    'Revolutionize Your\nHotel Operations',
                    style: TextStyle(
                      fontSize: isMobile ? 40 : 64,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Subheadline
                  SizedBox(
                    width: isMobile ? double.infinity : 600,
                    child: Text(
                      'Streamline bookings, manage staff, and enhance guest experiences with our all-in-one cloud-based hotel management solution.',
                      style: TextStyle(
                        fontSize: isMobile ? 16 : 20,
                        color: Colors.white.withOpacity(0.9),
                        height: 1.6,
                      ),
                    ),
                  ),

                  const SizedBox(height: 48),

                  // CTA Buttons
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 20,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Get Started Free',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward, size: 20),
                          ],
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white, width: 2),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 20,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.play_circle_outline, size: 20),
                            const SizedBox(width: 8),
                            const Text(
                              'Watch Demo',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 64),

                  // Trust Indicators
                  Wrap(
                    spacing: 32,
                    runSpacing: 16,
                    children: [
                      _buildTrustBadge('1000+', 'Hotels'),
                      _buildTrustBadge('50K+', 'Bookings'),
                      _buildTrustBadge('99.9%', 'Uptime'),
                      _buildTrustBadge('24/7', 'Support'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrustBadge(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.white.withOpacity(0.8),
          ),
        ),
      ],
    );
  }
}

/// Features Section
class _FeaturesSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 20 : 80,
        vertical: isMobile ? 60 : 100,
      ),
      child: Column(
        children: [
          // Section Header
          Text(
            'Everything You Need',
            style: Theme.of(context).textTheme.displayMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            'Powerful features to manage your hotel efficiently',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.gray600,
                ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 64),

          // Features Grid
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = Responsive.getGridColumns(context);
              return Wrap(
                spacing: 24,
                runSpacing: 24,
                children: [
                  _FeatureCard(
                    icon: Icons.book_online,
                    title: 'Smart Booking',
                    description:
                        'Intelligent booking system with real-time availability',
                    gradient: AppColors.primaryGradient,
                  ),
                  _FeatureCard(
                    icon: Icons.people,
                    title: 'Guest Management',
                    description:
                        'Comprehensive guest profiles and preferences tracking',
                    gradient: AppColors.accentGradient,
                  ),
                  _FeatureCard(
                    icon: Icons.dashboard,
                    title: 'Admin Dashboard',
                    description:
                        'Powerful analytics and insights for better decisions',
                    gradient: AppColors.successGradient,
                  ),
                  _FeatureCard(
                    icon: Icons.payment,
                    title: 'Payment Processing',
                    description: 'Secure multi-currency payment gateway integration',
                    gradient: AppColors.warningGradient,
                  ),
                  _FeatureCard(
                    icon: Icons.mobile_friendly,
                    title: 'Mobile Ready',
                    description: 'Responsive design works on any device',
                    gradient: AppColors.primaryGradient,
                  ),
                  _FeatureCard(
                    icon: Icons.cloud,
                    title: 'Cloud Based',
                    description: 'Access from anywhere, anytime with 99.9% uptime',
                    gradient: AppColors.accentGradient,
                  ),
                ].map((card) {
                  return SizedBox(
                    width: constraints.maxWidth / columns - 24,
                    child: card,
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String description;
  final List<Color> gradient;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.gradient,
  });

  @override
  State<_FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<_FeatureCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _isHovered
                ? AppColors.primary.withOpacity(0.5)
                : AppColors.gray200,
          ),
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: widget.gradient[0].withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ]
              : AppShadow.small,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: widget.gradient),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                widget.icon,
                color: Colors.white,
                size: 30,
              ),
            ),

            const SizedBox(height: 24),

            // Title
            Text(
              widget.title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),

            const SizedBox(height: 12),

            // Description
            Text(
              widget.description,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.gray600,
                    height: 1.6,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Stats Section
class _StatsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 80),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: AppColors.primaryGradient,
        ),
      ),
      child: Responsive.builder(
        context: context,
        mobile: _buildMobileStats(context),
        desktop: _buildDesktopStats(context),
      ),
    );
  }

  Widget _buildDesktopStats(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: _buildStatItems(),
    );
  }

  Widget _buildMobileStats(BuildContext context) {
    return Column(
      children: _buildStatItems(),
    );
  }

  List<Widget> _buildStatItems() {
    return [
      _StatItem(value: '1,000+', label: 'Hotels Worldwide'),
      _StatItem(value: '50,000+', label: 'Daily Bookings'),
      _StatItem(value: '99.9%', label: 'System Uptime'),
      _StatItem(value: '24/7', label: 'Customer Support'),
    ];
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;

  const _StatItem({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ],
      ),
    );
  }
}

/// Testimonials Section
class _TestimonialsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 100),
      child: Column(
        children: [
          Text(
            'Trusted by Hotel Owners',
            style: Theme.of(context).textTheme.displayMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 64),
          // Add testimonial cards here
        ],
      ),
    );
  }
}

/// CTA Section
class _CTASection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(80),
      padding: const EdgeInsets.all(80),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: AppColors.primaryGradient),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          const Text(
            'Ready to Transform Your Hotel?',
            style: TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          const Text(
            'Start your 14-day free trial today. No credit card required.',
            style: TextStyle(
              fontSize: 18,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 24),
            ),
            child: const Text(
              'Start Free Trial',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

/// Footer Section
class _FooterSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(80),
      color: AppColors.gray900,
      child: const Column(
        children: [
          Text(
            '© 2026 Rayhine. All rights reserved.',
            style: TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }
}
