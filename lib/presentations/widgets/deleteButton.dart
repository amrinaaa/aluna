import 'package:flutter/material.dart';

class DeleteButton extends StatelessWidget {
  final VoidCallback onPressed;
  final double size;
  final Color color;

  const DeleteButton({
    Key? key,
    required this.onPressed,
    this.size = 24.0,
    this.color = Colors.red,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(
        Icons.delete,
        size: size,
        color: color,
      ),
      onPressed: onPressed,
      tooltip: 'Hapus',
    );
  }
}
