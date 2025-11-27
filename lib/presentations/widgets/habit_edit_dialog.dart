import 'package:flutter/material.dart';
// Perbaiki impor ini
import 'package:papb_project/domain/models/plan_models.dart' as domain; // <--- PERBAIKAN DI SINI
import 'package:papb_project/theme/colors.dart';

class HabitEditDialog extends StatefulWidget {
  final domain.Habit? initialHabit; // <--- 'Habit' sekarang ditemukan

  const HabitEditDialog({super.key, this.initialHabit});

  @override
  State<HabitEditDialog> createState() => _HabitEditDialogState();
}

class _HabitEditDialogState extends State<HabitEditDialog> {
  // ... sisa state sama ...
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _targetController;
  String _selectedIconName = 'fitness_center'; // Default icon
  String _selectedColorHex = '#42A5F5'; // Default color (blue)

  final List<Map<String, dynamic>> _iconOptions = [
    {'name': 'fitness_center', 'icon': Icons.fitness_center},
    {'name': 'book', 'icon': Icons.book},
    {'name': 'self_improvement', 'icon': Icons.self_improvement},
    {'name': 'local_dining', 'icon': Icons.local_dining},
    {'name': 'sleep', 'icon': Icons.bedtime}, // <--- PERBAIKAN DI SINI
    {'name': 'water_drop', 'icon': Icons.water_drop},
    {'name': 'lightbulb', 'icon': Icons.lightbulb},
    {'name': 'clean_hands', 'icon': Icons.clean_hands},
  ];
  // ... sisa file sama ...
  final List<String> _colorOptions = [
    '#42A5F5', // Blue
    '#66BB6A', // Green
    '#FFC107', // Amber
    '#EF5350', // Red
    '#AB47BC', // Purple
    '#FF7043', // Deep Orange
    '#26A69A', // Teal
    '#78909C', // Blue Grey
  ];

  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.initialHabit?.title ?? '');
    _targetController = TextEditingController(
        text: widget.initialHabit?.targetPerDay.toString() ?? '1');

    if (widget.initialHabit != null) {
      _selectedIconName = widget.initialHabit!.iconName;
      _selectedColorHex = widget.initialHabit!.colorHex;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initialHabit == null ? "Tambah Habit Baru" : "Edit Habit"),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: "Nama Habit"),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama habit tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _targetController,
                decoration: const InputDecoration(labelText: "Target per Hari"),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Target tidak boleh kosong';
                  }
                  if (int.tryParse(value) == null || int.parse(value) <= 0) {
                    return 'Target harus angka positif';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Pemilih Ikon
              DropdownButtonFormField<String>(
                value: _selectedIconName,
                decoration: const InputDecoration(labelText: "Pilih Ikon"),
                items: _iconOptions.map((iconMap) {
                  return DropdownMenuItem<String>(
                    value: iconMap['name'] as String,
                    child: Row(
                      children: [
                        Icon(iconMap['icon'] as IconData,
                            color: Color(int.parse(
                                '0xFF${_selectedColorHex.replaceAll('#', '')}'))),
                        const SizedBox(width: 8),
                        Text(iconMap['name'] as String),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedIconName = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              // Pemilih Warna
              InputDecorator(
                decoration: const InputDecoration(
                  labelText: "Pilih Warna",
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _colorOptions.map((colorHex) {
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedColorHex = colorHex;
                          });
                        },
                        child: Container(
                          width: 36,
                          height: 36,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: Color(int.parse(
                                '0xFF${colorHex.replaceAll('#', '')}')),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _selectedColorHex == colorHex
                                  ? AppColors.primary
                                  : Colors.transparent,
                              width: 3,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Batal"),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final newHabit = domain.Habit(
                title: _titleController.text,
                iconName: _selectedIconName,
                colorHex: _selectedColorHex,
                targetPerDay: int.parse(_targetController.text),
              );
              Navigator.of(context).pop(newHabit);
            }
          },
          child: Text(widget.initialHabit == null ? "Tambah" : "Simpan"),
        ),
      ],
    );
  }
}