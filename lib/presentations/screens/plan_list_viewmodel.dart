import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:papb_project/data/local/app_database.dart';
import 'package:papb_project/data/repositories/auth_repository.dart';
import 'package:papb_project/data/repositories/plan_repository.dart';

class PlanListViewModel extends ChangeNotifier {
  final PlanRepository _planRepository;
  final AuthRepository _authRepository;

  PlanListViewModel(this._planRepository, this._authRepository) {
    _initialize();
  }

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Stream<List<PlanEntry>> _plansStream = const Stream.empty();
  Stream<List<PlanEntry>> get plansStream => _plansStream;

  Future<void> _initialize() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authRepository.getLoggedInUser();
      if (user == null) {
        throw Exception("User not logged in.");
      }
      _plansStream = _planRepository.watchPlansByUserId(user.id);
    } catch (e) {
      _errorMessage = "Gagal memuat data: $e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deletePlan(int localPlanId) async {
    _errorMessage = null;
    try {
      await _planRepository.deletePlan(localPlanId);
    } catch (e) {
      _errorMessage = "Gagal menghapus plan: $e";
      notifyListeners();
      rethrow;
    }
  }
}
