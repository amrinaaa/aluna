import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/colors.dart';

class StatusData extends StatelessWidget {
  final String text;

  const StatusData({
    super.key,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontStyle: FontStyle.italic,
        fontSize: 14,
        color: AppColors.grey,
      ),
    );
  }
}
