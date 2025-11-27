import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:papb_project/data/repositories/plan_repository.dart';
import 'package:papb_project/domain/models/plan_models.dart' as domain;

class AddPlanViewModel extends ChangeNotifier {
  final PlanRepository _planRepository;

  AddPlanViewModel(this._planRepository);

  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final descController = TextEditingController();

  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 7));
  DateTime get startDate => _startDate;
  DateTime get endDate => _endDate;

  final List<domain.Habit> _habits = [];
  List<domain.Habit> get habits => _habits;

  File? _selectedImage;
  File? get selectedImage => _selectedImage;

  final ImagePicker _picker = ImagePicker();

  bool _isLoading = false;
  String? _errorMessage;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void setStartDate(DateTime date) {
    _startDate = date;
    if (_endDate.isBefore(_startDate)) {
      _endDate = _startDate;
    }
    notifyListeners();
  }

  void setEndDate(DateTime date) {
    _endDate = date;
    if (_startDate.isAfter(_endDate)) {
      _startDate = _endDate;
    }
    notifyListeners();
  }

  void addHabit(domain.Habit newHabit) {
    _habits.add(newHabit);
    notifyListeners();
  }

  void editHabit(int index, domain.Habit editedHabit) {
    if (index >= 0 && index < _habits.length) {
      _habits[index] = editedHabit;
      notifyListeners();
    }
  }

  void deleteHabit(int index) {
    if (index >= 0 && index < _habits.length) {
      _habits.removeAt(index);
      notifyListeners();
    }
  }

  Future<void> pickImage() async {
    try {
      final XFile? pickedFile =
      await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (pickedFile != null) {
        _selectedImage = File(pickedFile.path);
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = "Gagal mengambil gambar: $e";
      notifyListeners();
    }
  }

  void removeImage() {
    _selectedImage = null;
    notifyListeners();
  }

  Future<void> savePlan() async {
    if (formKey.currentState == null || !formKey.currentState!.validate()) {
      _errorMessage = "Harap isi semua field yang wajib diisi.";
      notifyListeners();
      return;
    }

    if (_habits.isEmpty) {
      _errorMessage = "Harap tambahkan minimal satu habit.";
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newPlan = domain.Plan(
        title: titleController.text,
        description: descController.text,
        startDate: _startDate,
        endDate: _endDate,
        habits: _habits,
        localImageFile: _selectedImage, // <-- MASUKKAN GAMBAR DI SINI
      );

      // Panggil repository (file di Canvas Anda)
      await _planRepository.createPlan(newPlan);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descController.dispose();
    super.dispose();
  }
}

