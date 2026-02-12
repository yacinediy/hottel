import 'package:flutter/material.dart';
import 'package:hotel_management_web/core/config/theme_config.dart';
import 'package:hotel_management_web/core/utils/responsive.dart';

/// Modern Web Navbar with Glassmorphism
class WebNavbar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final List<NavbarItem>? items;
  final Widget? leading;
  final List<Widget>? actions;
  final bool transparent;
  final bool showLogo;

  const WebNavbar({
    super.key,
    this.title,
    this.items,
    this.leading,
    this.actions,
    this.transparent = false,
    this.showLogo = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(70);

  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;

    return Container(
      height: context.navbarHeight,
      decoration: BoxDecoration(
        color: transparent
            ? Colors.transparent
            : Theme.of(context).scaffoldBackgroundColor.withOpacity(0.95),
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.darkBorder
                : AppColors.gray200,
            width: 1,
          ),
        ),
        boxShadow: transparent
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 16 : 32,
        ),
        child: Row(
          children: [
            // Logo
            if (showLogo) _buildLogo(context),
            
            if (showLogo) const SizedBox(width: 24),

            // Title or Navigation Items
            if (!isMobile && items != null) ...[
              const Spacer(),
              _buildNavItems(context),
            ],

            const Spacer(),

            // Actions
            if (actions != null) ...[
              ...actions!,
            ] else ...[
              _buildDefaultActions(context),
            ],

            // Mobile Menu Button
            if (isMobile)
              IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () => _showMobileMenu(context),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: AppColors.primaryGradient,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.hotel,
            color: Colors.white,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'Rayhine',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
        ),
      ],
    );
  }

  Widget _buildNavItems(BuildContext context) {
    if (items == null) return const SizedBox.shrink();

    return Row(
      children: items!
          .map((item) => _NavbarItemWidget(item: item))
          .toList(),
    );
  }

  Widget _buildDefaultActions(BuildContext context) {
    return Row(
      children: [
        // Theme Toggle
        IconButton(
          icon: Icon(
            Theme.of(context).brightness == Brightness.dark
                ? Icons.light_mode
                : Icons.dark_mode,
          ),
          onPressed: () {
            // TODO: Toggle theme
          },
        ),

        const SizedBox(width: 8),

        // Login Button
        OutlinedButton(
          onPressed: () {},
          child: const Text('Login'),
        ),

        const SizedBox(width: 12),

        // Sign Up Button
        ElevatedButton(
          onPressed: () {},
          child: const Text('Sign Up'),
        ),
      ],
    );
  }

  void _showMobileMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.gray300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            if (items != null)
              ...items!.map((item) => ListTile(
                    leading: item.icon,
                    title: Text(item.label),
                    onTap: () {
                      Navigator.pop(context);
                      item.onTap?.call();
                    },
                  )),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _NavbarItemWidget extends StatefulWidget {
  final NavbarItem item;

  const _NavbarItemWidget({required this.item});

  @override
  State<_NavbarItemWidget> createState() => _NavbarItemWidgetState();
}

class _NavbarItemWidgetState extends State<_NavbarItemWidget> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.item.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: _isHovered
                ? AppColors.primary.withOpacity(0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              if (widget.item.icon != null) ...[
                widget.item.icon!,
                const SizedBox(width: 8),
              ],
              Text(
                widget.item.label,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: _isHovered ? FontWeight.w600 : FontWeight.w500,
                      color: _isHovered ? AppColors.primary : null,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NavbarItem {
  final String label;
  final Widget? icon;
  final VoidCallback? onTap;

  NavbarItem({
    required this.label,
    this.icon,
    this.onTap,
  });
}
