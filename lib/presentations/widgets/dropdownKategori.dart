import 'package:flutter/material.dart';
import '../../theme/colors.dart';

class CategoryDropdown extends StatelessWidget {
  final List<Map<String, String>> items;
  final String? selectedValue;
  final Function(String?) onChanged;
  final VoidCallback onAdd;
  final Function(String id)? onDelete;
  final String label;
  final String emptyText;

  const CategoryDropdown({
    super.key,
    required this.items,
    this.selectedValue,
    required this.onChanged,
    required this.onAdd,
    this.onDelete,
    required this.label,
    required this.emptyText,
  });

  @override
  Widget build(BuildContext context) {
    // Controller untuk menampilkan teks di dalam field
    final TextEditingController controller = TextEditingController(
      text: items.firstWhere(
            (item) => item['id'] == selectedValue,
        orElse: () => {'name': ''},
      )['name'],
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: DropdownMenu<String>(
            initialSelection: selectedValue,
            controller: controller,
            onSelected: onChanged,
            width: MediaQuery.of(context).size.width - 48 - 50, // Lebar layar - padding - lebar tombol

            // --- PERBAIKAN UTAMA DI SINI ---
            // 'label' adalah parameter langsung dari DropdownMenu
            label: Text(label),

            // Styling untuk border dan padding tetap di sini
            inputDecorationTheme: InputDecorationTheme(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14.0),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),

            dropdownMenuEntries: items.map((item) {
              return DropdownMenuEntry<String>(
                value: item['id']!,
                label: item['name']!,
                trailingIcon: onDelete != null
                    ? IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  onPressed: () => onDelete!(item['id']!),
                )
                    : null,
              );
            }).toList(),
          ),
        ),

        // Tombol "Tambah"
        IconButton(
          icon: const Icon(Icons.add_circle, color: AppColors.primary, size: 28),
          onPressed: onAdd,
          tooltip: 'Tambah Kategori Baru',
        ),
      ],
    );
  }
}