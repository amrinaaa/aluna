import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/colors.dart';

class MoodSelector extends StatefulWidget {
  const MoodSelector({super.key});

  @override
  State<MoodSelector> createState() => _MoodSelectorState();
}

class _MoodSelectorState extends State<MoodSelector> {
  int? selectedIndex;
  final List<String> moods = ["Happy", "Calm", "Manic", "Angry", "Sad"];
  final List<String> emojis = ["😊", "😌", "🤪", "😡", "😢"];
  final List<Color> colors = [
    Colors.yellow,
    Colors.greenAccent,
    Colors.purpleAccent,
    Colors.redAccent,
    Colors.blueAccent
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: List.generate(emojis.length, (i) {
        final isSelected = selectedIndex == i;
        return GestureDetector(
          onTap: () => setState(() => selectedIndex = i),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isSelected ? colors[i].withOpacity(0.7) : colors[i].withOpacity(0.3),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  emojis[i],
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                moods[i],
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: isSelected ? colors[i] : AppColors.grey,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
