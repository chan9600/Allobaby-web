import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/export.dart';
import 'package:savemom/model/recent_user.dart';
import 'package:savemom/Config/Colors.dart';

class UserCard extends StatelessWidget {
  final UserModel user;
  final String userType;
  const UserCard({super.key, required this.user, required this.userType});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.95),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Avatar with decorative ring
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: getPrimaryColor(context).withOpacity(0.3),
                    width: 3,
                  ),
                ),
                child: ClipOval(
                  child: renderUserImage(user.image, 70),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                user.name.tr,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: getPrimaryColor(context).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  userType.tr,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: getPrimaryColor(context),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget renderUserImage(String? imageUrl, double size) {
    return CachedNetworkImage(
      imageUrl: imageUrl ?? '',
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorWidget: (context, error, stackTrace) => Icon(Icons.person, size: size),
    );
  }
}
