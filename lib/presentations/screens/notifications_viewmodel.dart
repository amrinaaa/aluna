// File: presentations/screens/notifications_viewmodel.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:papb_project/data/local/app_database.dart';
import 'package:papb_project/data/repositories/auth_repository.dart';
import 'package:papb_project/data/repositories/plan_repository.dart';

class NotificationsViewModel extends ChangeNotifier {
  final PlanRepository _planRepository;
  final AuthRepository _authRepository;

  NotificationsViewModel(this._planRepository, this._authRepository) {
    _initialize();
  }

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<PlanEntry> _expiredPlans = [];
  /// Mengembalikan daftar plan yang sudah berakhir (endDate < sekarang).
  List<PlanEntry> get expiredPlans => _expiredPlans;

  StreamSubscription? _plansSubscription;

  Future<void> _initialize() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authRepository.getLoggedInUser();
      if (user == null) {
        throw Exception("User not logged in.");
      }

      // Mendengarkan semua perubahan pada data plan
      _plansSubscription = _planRepository.watchPlansByUserId(user.id).listen(
              (allPlans) {
            final now = DateTime.now();

            // Filter plan: hanya ambil yang tanggal berakhirnya sebelum hari ini
            _expiredPlans = allPlans.where((plan) {
              // Kita gunakan isBefore untuk membandingkan
              return plan.endDate.isBefore(now);
            }).toList();

            // Urutkan dari yang terbaru berakhir
            _expiredPlans.sort((a, b) => b.endDate.compareTo(a.endDate));

            _isLoading = false;
            _errorMessage = null;
            notifyListeners();
          },
          onError: (e) {
            _errorMessage = "Gagal memuat data: $e";
            _isLoading = false;
            notifyListeners();
          }
      );

    } catch (e) {
      _errorMessage = "Gagal memulai: $e";
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _plansSubscription?.cancel();
    super.dispose();
  }
}