import 'dart:async';
import 'package:flutter/material.dart';
import 'package:papb_project/data/local/app_database.dart';
import 'package:papb_project/data/repositories/plan_repository.dart';
import 'package:papb_project/domain/models/plan_models.dart' as domain;

class PlanDetailViewModel extends ChangeNotifier {
  final PlanRepository _planRepository;
  final int localPlanId;

  PlanDetailViewModel(this._planRepository, this.localPlanId) {
    _listenToData();
  }

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  PlanEntry? _plan;
  PlanEntry? get plan => _plan;

  List<HabitEntry> _habits = [];
  List<HabitEntry> get habits => _habits;

  StreamSubscription? _planSub;
  StreamSubscription? _habitsSub;

  // <-- BARU: Getter untuk menghitung progres
  int get completedHabitCount {
    // Menghitung jumlah habit yang isCompleted == true
    return _habits.where((h) => h.isCompleted).length;
  }

  int get totalHabitCount {
    return _habits.length;
  }

  double get habitCompletionProgress {
    if (_habits.isEmpty) {
      return 0.0; // Hindari pembagian oleh nol
    }
    // Menghasilkan nilai antara 0.0 dan 1.0
    return completedHabitCount / totalHabitCount;
  }
  // <-- AKHIR PERUBAHAN BARU

  void _listenToData() {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _planSub = _planRepository.watchPlanById(localPlanId).listen((planData) {
        _plan = planData;
        if (!_isLoading) notifyListeners();
      });

      _habitsSub =
          _planRepository.watchHabitsForPlan(localPlanId).listen((habitData) {
            _habits = habitData; // <-- Perubahan di sini akan memicu getter progres
            _isLoading = false;
            notifyListeners();
          });
    } catch (e) {
      _errorMessage = "Gagal memuat data: $e";
      _isLoading = false;
      notifyListeners();
    }
  }

  void toggleHabitCompletion(int habitId, bool newCompletionState) async {
    try {
      await _planRepository.updateHabitCompletion(habitId, newCompletionState);
    } catch (e) {
      _errorMessage = "Gagal memperbarui status habit: $e";
      notifyListeners();
    }
  }

  Future<void> addNewHabit(domain.Habit newHabit) async {
    _errorMessage = null;
    try {
      await _planRepository.addNewHabitToPlan(localPlanId, newHabit);
    } catch (e) {
      _errorMessage = "Gagal menambahkan habit baru: $e";
      notifyListeners();
    }
  }

  Future<void> deleteHabit(HabitEntry habit) async {
    _errorMessage = null;
    try {
      await _planRepository.deleteHabit(habit);
    } catch (e) {
      _errorMessage = "Gagal menghapus habit: $e";
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _planSub?.cancel();
    _habitsSub?.cancel();
    super.dispose();
  }
}