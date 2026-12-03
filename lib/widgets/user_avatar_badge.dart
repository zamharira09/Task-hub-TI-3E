import 'package:flutter/material.dart';

class UserAvatarBadge extends StatelessWidget {
  final String userName;
  final String userRole;

  const UserAvatarBadge({
    super.key,
    required this.userName,
    required this.userRole,
  });

  String _getInitials(String name) {
    if (name.trim().isEmpty) return 'U';
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = userRole.trim().toLowerCase() == 'admin';

    return Container(
      padding: const EdgeInsets.fromLTRB(4, 4, 11, 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.22),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 25,
            height: 25,
            decoration: BoxDecoration(
              color: isAdmin
                  ? const Color(0xFFF59E0B)
                  : const Color(0xFF0284C7),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                _getInitials(
                  userName.isNotEmpty
                      ? userName
                      : (isAdmin ? 'Admin' : 'Mahasiswa'),
                ),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 7),
          Text(
            isAdmin ? 'Admin' : 'Mahasiswa',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
