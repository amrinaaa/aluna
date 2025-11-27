import 'package:flutter/material.dart';
import '../../theme/colors.dart';

class AddButton extends StatelessWidget {
  final double size;
  final VoidCallback? onTap;
  final Color? color;

  const AddButton({
    super.key,
    this.size = 28,
    this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(
        Icons.add,
        color: color ?? AppColors.primary,
        size: size,
      ),
    );
  }
}