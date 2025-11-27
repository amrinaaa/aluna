class Habit {
  final int? id;
  final String? remoteId;
  final String title;
  final String iconName;
  final String colorHex;
  final int targetPerDay;
  bool isSynced;

  Habit({
    this.id,
    this.remoteId,
    required this.title,
    required this.iconName,
    required this.colorHex,
    this.targetPerDay = 1,
    this.isSynced = false,
  });

  Habit copyWith({
    int? id,
    String? remoteId,
    String? title,
    String? iconName,
    String? colorHex,
    int? targetPerDay,
    bool? isSynced,
  }) {
    return Habit(
      id: id ?? this.id,
      remoteId: remoteId ?? this.remoteId,
      title: title ?? this.title,
      iconName: iconName ?? this.iconName,
      colorHex: colorHex ?? this.colorHex,
      targetPerDay: targetPerDay ?? this.targetPerDay,
      isSynced: isSynced ?? this.isSynced,
    );
  }
}