// lib/data/models/mood_models.dart
// (Anda mungkin perlu membuat folder 'models' jika belum ada)

import 'package:flutter/material.dart';

class Mood {
  final String name;
  final String emoji;
  final Color color;

  const Mood({
    required this.name,
    required this.emoji,
    required this.color,
  });
}

// Daftar mood yang tersedia, diambil dari widget mood.dart Anda
final List<Mood> availableMoods = [
  const Mood(
    name: "Happy",
    emoji: "😊", // Emoji Anda "馃槉" sepertinya salah render, saya ganti
    color: Colors.yellow,
  ),
  const Mood(
    name: "Calm",
    emoji: "😌", // "馃槍"
    color: Colors.greenAccent,
  ),
  const Mood(
    name: "Manic",
    emoji: "🤪", // "馃お"
    color: Colors.purpleAccent,
  ),
  const Mood(
    name: "Angry",
    emoji: "😠", // "馃槨"
    color: Colors.redAccent,
  ),
  const Mood(
    name: "Sad",
    emoji: "😢", // "馃槩"
    color: Colors.blueAccent,
  ),
];