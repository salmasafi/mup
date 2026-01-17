import 'package:flutter/material.dart';
import 'package:badges/badges.dart' as badges;

class NotificationBadge extends StatelessWidget {
  final int count;
  final Widget child;
  final VoidCallback? onTap;

  const NotificationBadge({
    super.key,
    required this.count,
    required this.child,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: badges.Badge(
        position: badges.BadgePosition.topEnd(top: -5, end: -5),
        showBadge: count > 0,
        badgeContent: Text(
          count > 99 ? '99+' : count.toString(),
          style: const TextStyle(color: Colors.white, fontSize: 10),
        ),
        badgeStyle: const badges.BadgeStyle(badgeColor: Colors.red),
        child: child,
      ),
    );
  }
}
