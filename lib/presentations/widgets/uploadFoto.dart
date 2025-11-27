import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/colors.dart';
import 'deleteButton.dart';

class UploadCoverWidget extends StatelessWidget {
  final File? coverImage;
  final void Function(File pickedImage) onImagePicked;
  final VoidCallback? onDelete;

  const UploadCoverWidget({
    Key? key,
    required this.coverImage,
    required this.onImagePicked,
    this.onDelete,
  }) : super(key: key);

  Future<void> _pickImage(BuildContext context) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      onImagePicked(File(pickedFile.path));
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _pickImage(context),
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary.withOpacity(0.5)),
          color: Colors.grey[100],
        ),
        child: coverImage == null
            ? Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.upload_file, size: 40, color: Colors.grey),
            const SizedBox(height: 8),
            Text(
              "Upload Foto Cover",
              style: GoogleFonts.poppins(color: Colors.grey),
            ),
          ],
        )
            : Stack(
          children: [
            Padding(
              padding: const EdgeInsets.only(
                top: 12,  // jarak atas
                left: 12, // jarak kiri
                right: 12, // jarak kanan
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  coverImage!,
                  fit: BoxFit.contain, // biar sesuai area
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: DeleteButton(
                onPressed: onDelete ?? () {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}
