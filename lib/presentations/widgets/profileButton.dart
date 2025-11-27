import 'package:flutter/material.dart';
import '../../theme/colors.dart';

class ProfileIcon extends StatelessWidget {
  final VoidCallback? onTap;
  final double size;
  final String? imageUrl;

  const ProfileIcon({
    super.key,
    this.onTap,
    this.size = 40,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CircleAvatar(
        radius: size / 2,
        backgroundColor: AppColors.primary.withOpacity(0.2),
        backgroundImage: imageUrl != null ? NetworkImage(imageUrl!) : null,
        child: imageUrl == null
            ? Icon(
          Icons.person,
          color: AppColors.primary,
          size: size * 0.6,
        )
            : null,
      ),
    );
  }
}
