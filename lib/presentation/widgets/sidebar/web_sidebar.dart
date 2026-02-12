import 'package:flutter/material.dart';
import 'package:hotel_management_web/core/config/theme_config.dart';

/// Modern Sidebar Navigation for Desktop
class WebSidebar extends StatefulWidget {
  final List<SidebarItem> items;
  final String? currentRoute;
  final bool collapsed;
  final VoidCallback? onToggleCollapse;

  const WebSidebar({
    super.key,
    required this.items,
    this.currentRoute,
    this.collapsed = false,
    this.onToggleCollapse,
  });

  @override
  State<WebSidebar> createState() => _WebSidebarState();
}

class _WebSidebarState extends State<WebSidebar>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _widthAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    
    _widthAnimation = Tween<double>(
      begin: 280,
      end: 80,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void didUpdateWidget(WebSidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.collapsed != oldWidget.collapsed) {
      if (widget.collapsed) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _widthAnimation,
      builder: (context, child) {
        return Container(
          width: _widthAnimation.value,
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : AppColors.white,
            border: Border(
              right: BorderSide(
                color: isDark ? AppColors.darkBorder : AppColors.gray200,
                width: 1,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(2, 0),
              ),
            ],
          ),
          child: Column(
            children: [
              // Sidebar Header
              _buildHeader(context),

              const SizedBox(height: 24),

              // Sidebar Items
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: widget.items.length,
                  itemBuilder: (context, index) {
                    final item = widget.items[index];
                    
                    if (item.isDivider) {
                      return _buildDivider();
                    }
                    
                    if (item.isHeader && !widget.collapsed) {
                      return _buildSectionHeader(context, item);
                    }
                    
                    return _SidebarItemWidget(
                      item: item,
                      isActive: widget.currentRoute == item.route,
                      collapsed: widget.collapsed,
                    );
                  },
                ),
              ),

              // Footer
              _buildFooter(context),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          // Logo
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

          if (!widget.collapsed) ...[
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Rayhine',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
          ],

          // Collapse Toggle
          IconButton(
            icon: Icon(
              widget.collapsed
                  ? Icons.keyboard_arrow_right
                  : Icons.keyboard_arrow_left,
              size: 20,
            ),
            onPressed: widget.onToggleCollapse,
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Divider(
        color: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkBorder
            : AppColors.gray200,
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, SidebarItem item) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, top: 16, bottom: 8),
      child: Text(
        item.label.toUpperCase(),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
              color: AppColors.gray500,
            ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: widget.collapsed
          ? IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () {},
            )
          : OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.settings, size: 18),
              label: const Text('Settings'),
            ),
    );
  }
}

class _SidebarItemWidget extends StatefulWidget {
  final SidebarItem item;
  final bool isActive;
  final bool collapsed;

  const _SidebarItemWidget({
    required this.item,
    required this.isActive,
    required this.collapsed,
  });

  @override
  State<_SidebarItemWidget> createState() => _SidebarItemWidgetState();
}

class _SidebarItemWidgetState extends State<_SidebarItemWidget> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.item.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(bottom: 4),
          padding: EdgeInsets.symmetric(
            horizontal: widget.collapsed ? 12 : 16,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: widget.isActive
                ? AppColors.primary.withOpacity(0.1)
                : _isHovered
                    ? (isDark
                        ? AppColors.darkBorder.withOpacity(0.5)
                        : AppColors.gray100)
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: widget.isActive
                ? Border.all(
                    color: AppColors.primary.withOpacity(0.3),
                    width: 1,
                  )
                : null,
          ),
          child: Row(
            children: [
              // Icon
              Icon(
                widget.item.icon,
                size: 22,
                color: widget.isActive
                    ? AppColors.primary
                    : (isDark ? AppColors.darkText : AppColors.gray700),
              ),

              if (!widget.collapsed) ...[
                const SizedBox(width: 16),

                // Label
                Expanded(
                  child: Text(
                    widget.item.label,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: widget.isActive
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: widget.isActive
                              ? AppColors.primary
                              : (isDark
                                  ? AppColors.darkText
                                  : AppColors.gray800),
                        ),
                  ),
                ),

                // Badge
                if (widget.item.badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      widget.item.badge!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class SidebarItem {
  final String label;
  final IconData icon;
  final String? route;
  final VoidCallback? onTap;
  final String? badge;
  final bool isDivider;
  final bool isHeader;

  SidebarItem({
    required this.label,
    this.icon = Icons.circle,
    this.route,
    this.onTap,
    this.badge,
    this.isDivider = false,
    this.isHeader = false,
  });

  factory SidebarItem.divider() {
    return SidebarItem(
      label: '',
      isDivider: true,
    );
  }

  factory SidebarItem.header(String label) {
    return SidebarItem(
      label: label,
      isHeader: true,
    );
  }
}
