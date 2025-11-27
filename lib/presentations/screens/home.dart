import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:papb_project/data/local/app_database.dart';
import 'package:papb_project/data/repositories/auth_repository.dart';
import 'package:papb_project/data/repositories/kategori_journal_repository.dart';
import 'package:papb_project/data/repositories/plan_repository.dart';
import 'package:papb_project/presentations/widgets/addButton.dart';
import 'package:papb_project/presentations/widgets/cardImage.dart';
import 'package:papb_project/presentations/widgets/konfirmasi.dart';
import 'package:papb_project/presentations/widgets/mood.dart';
import 'package:papb_project/presentations/widgets/profileButton.dart';
import 'package:papb_project/presentations/widgets/statusData.dart';
import 'package:papb_project/presentations/widgets/subTitle.dart';
import 'package:papb_project/theme/colors.dart';
import 'package:papb_project/utils/greeting.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _username = "Memuat...";

  late Stream<List<JournalCategory>> _categoriesStream;
  late Stream<List<PlanEntry>> _plansStream;
  bool _isStreamsInitialized = false;
  bool _didInit = false;
  late final AuthRepository _authRepository;
  late final CategoryRepository _categoryRepository;
  late final PlanRepository _planRepository;

  bool _isNavigating = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didInit) {
      _authRepository = context.read<AuthRepository>();
      _categoryRepository = context.read<CategoryRepository>();
      _planRepository = context.read<PlanRepository>();
      _initializeData();
      _didInit = true;
    }
  }

  Future<void> _initializeData() async {
    await _loadUserData();

    final user = await _authRepository.getLoggedInUser();
    if (user != null && mounted) {
      setState(() {
        _categoriesStream = _categoryRepository.watchCategoriesByUserId(user.id);
        _plansStream = _planRepository.watchPlansByUserId(user.id);
        _isStreamsInitialized = true;
      });
    }
  }

  Future<void> _loadUserData() async {
    final user = await _authRepository.getLoggedInUser();
    if (user != null && mounted) {
      final username = user.displayName.isNotEmpty
          ? user.displayName
          : (user.email.split('@').first.isNotEmpty
          ? user.email.split('@').first
          : "Pengguna");
      setState(() {
        _username = username;
      });
    } else if (mounted) {
      setState(() {
        _username = "Pengguna";
      });
    }
  }

  void _handleLogout() async {
    await showConfirmationDialog(
      context: context,
      title: 'Konfirmasi Logout',
      content: 'Apakah Anda yakin ingin keluar dari akun ini?',
      confirmText: 'Logout',
      onConfirm: () async {
        try {
          await _authRepository.logout();
          if (mounted) {
            context.go('/get_started');
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Logout gagal. Silakan coba lagi."),
                backgroundColor: AppColors.red,
              ),
            );
          }
        }
      },
    );
  }

  void _safeNavigate(Function navigationCall) {
    if (_isNavigating) return;

    setState(() {
      _isNavigating = true;
    });

    navigationCall();

    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) {
        setState(() {
          _isNavigating = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final greeting = Greeting.getTimeGreeting();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(color: AppColors.primary),
        actions: [
          IconButton(
            onPressed: () => _safeNavigate(() {
              context.push('/notifications');
            }),
            icon: const Icon(Icons.notifications, color: AppColors.primary, size: 28),
          ),
          const SizedBox(width: 8),
          ProfileIcon(
            size: 28,
            onTap: () {
              print("Navigasi ke /profile (dinonaktifkan)");
            },
          ),
          const SizedBox(width: 12),
          IconButton(
            onPressed: _handleLogout,
            icon: const Icon(Icons.logout, color: AppColors.primary, size: 28),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Selamat $greeting\n$_username',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              const SubtitleText(text: 'Bagaimana Mood Anda?'),
              const SizedBox(height: 14),
              const MoodSelector(),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () => _safeNavigate(() {
                      context.push('/journal');
                    }),
                    child: const SubtitleText(text: '📔 My Journal'),
                  ),
                  AddButton(
                    size: 24,
                    onTap: () => _safeNavigate(() {
                      context.push('/add-journal');
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              !_isStreamsInitialized
                  ? const Center(child: CircularProgressIndicator())
                  : StreamBuilder<List<JournalCategory>>(
                stream: _categoriesStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return const StatusData(text: "Gagal memuat data");
                  }
                  final categories = snapshot.data ?? [];
                  if (categories.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: StatusData(text: "Belum ada data jurnal"),
                    );
                  }
                  return SizedBox(
                    height: 180,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        return CardImage(
                          imageUrl: category.coverUrl,
                          title: category.name,
                          isJournal: true,
                          onTap: () => _safeNavigate(() {
                            final categoryId = category.id;
                            context.pushNamed(
                              'journal-detail',
                              pathParameters: {'categoryId': categoryId},
                            );
                          }),
                        );
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // 1. Bungkus SubtitleText dengan InkWell
                  InkWell(
                    onTap: () => _safeNavigate(() {
                      // 2. Arahkan ke halaman daftar plan baru
                      context.push('/plan-list');
                    }),
                    child: const SubtitleText(text: '📋 Plan & Habit'),
                  ),
                  // Tombol AddButton ini tetap mengarah ke add-plan untuk "quick add"
                  AddButton(
                    size: 24,
                    onTap: () => _safeNavigate(() {
                      context.push('/add-plan');
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              !_isStreamsInitialized
                  ? const Center(child: CircularProgressIndicator())
                  : StreamBuilder<List<PlanEntry>>(
                stream: _plansStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return const StatusData(text: "Gagal memuat rencana");
                  }
                  final plans = snapshot.data ?? [];
                  if (plans.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: StatusData(text: "Belum ada plan"),
                    );
                  }
                  return SizedBox(
                    height: 180,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: plans.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final plan = plans[index];
                        return CardImage(
                          imageUrl: plan.coverUrl,
                          title: plan.title,
                          isJournal: false,
                          onTap: () => _safeNavigate(() {
                            final planId = plan.id.toString();
                            context.pushNamed(
                              'plan-detail',
                              pathParameters: {'id': planId},
                            );
                          }),
                        );
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
