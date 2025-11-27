import 'dart:io';
import 'habbit_models.dart';
export 'habbit_models.dart';

class Plan {
  final int? id;
  final String? remoteId;
  final String title;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final List<Habit> habits;
  bool isSynced;

  final String? coverUrl;
  final File? localImageFile;

  Plan({
    this.id,
    this.remoteId,
    required this.title,
    required this.description,
    required this.startDate,
    required this.endDate,
    this.habits = const [],
    this.isSynced = false,
    this.coverUrl,
    this.localImageFile,
  });

  Plan copyWith({
    int? id,
    String? remoteId,
    String? title,
    String? description,
    DateTime? startDate,
    DateTime? endDate,
    List<Habit>? habits,
    bool? isSynced,
    String? coverUrl,
    File? localImageFile,
  }) {
    return Plan(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      title: title ?? this.title,
      description: description ?? this.description,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      habits: habits ?? this.habits,
      isSynced: isSynced ?? this.isSynced,
      coverUrl: coverUrl ?? this.coverUrl,
      localImageFile: localImageFile ?? this.localImageFile,
    );
  }
}

