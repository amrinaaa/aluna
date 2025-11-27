import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:papb_project/presentations/screens/get_started.dart';
import 'package:papb_project/presentations/screens/register.dart';
import 'package:papb_project/presentations/screens/login.dart';
import 'package:papb_project/presentations/screens/home.dart';
import 'package:papb_project/presentations/screens/splash.dart';
import 'package:papb_project/presentations/screens/add_journal.dart';
import 'package:papb_project/presentations/screens/add_kategori_journal.dart';
import 'package:papb_project/presentations/screens/journal.dart';
import 'package:papb_project/presentations/screens/journal_detail.dart';
import 'package:papb_project/presentations/screens/edit_journal.dart';
import 'package:papb_project/presentations/screens/add_plan.dart';
import 'package:papb_project/presentations/screens/plan_detail.dart';
import 'package:papb_project/presentations/screens/plan_list.dart';
import 'package:papb_project/presentations/screens/notifications.dart';


class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/get_started',
        name: 'get_started',
        builder: (context, state) => const GetStartedPage(),
        routes: [
          GoRoute(
            path: 'signup',
            name: 'signup',
            builder: (context, state) => const SignUpPage(),
          ),
          GoRoute(
            path: 'login',
            name: 'login',
            builder: (context, state) => const SignInPage(),
          ),
        ],
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomePage(),
      ),

      GoRoute(
        path: '/add-journal',
        name: 'add-journal',
        builder: (context, state) => const AddJournalPage(),
      ),

      GoRoute(
        path: '/add-kategori-journal',
        name: 'add-kategori-journal',
        builder: (context, state) => const AddKategoriJournalPage(),
      ),

      GoRoute(
        path: '/journal',
        name: 'journal',
        builder: (context, state) => const JournalPage(),
      ),

      GoRoute(
        path: '/journal/:categoryId',
        name: 'journal-detail',
        builder: (context, state) {
          final categoryId = state.pathParameters['categoryId']!;
          // Pass it to the JournalPage
          return JournalPage(categoryId: categoryId);
        },
      ),

      GoRoute(
        path: '/journal-detail/:journalId',
        name: 'journal-item-detail',
        builder: (context, state) {
          final journalId = state.pathParameters['journalId']!;
          return JournalDetailPage(journalId: journalId);
        },
      ),

      GoRoute(
        path: '/edit-journal/:journalId',
        name: 'edit-journal',
        builder: (context, state) {
          final journalId = state.pathParameters['journalId']!;
          return EditJournalPage(journalId: journalId);
        },
      ),

      GoRoute(
        path: '/add-plan',
        name: 'add-plan',
        builder: (context, state) => const AddPlanScreen(),
      ),

      GoRoute(
        path: '/plan-list',
        name: 'plan-list',
        builder: (context, state) => const PlanListScreen(),
      ),

      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),

      GoRoute(
        path: '/plan-detail/:id',
        name: 'plan-detail',
        builder: (context, state) {
          final localPlanId = int.parse(state.pathParameters['id']!);
          return PlanDetailScreen(localPlanId: localPlanId);
        },
      ),

      GoRoute(
        path: '/edit-plan/:id',
        name: 'edit-plan',
        builder: (context, state) {
          final localPlanId = int.parse(state.pathParameters['id']!);

          return Scaffold(
            appBar: AppBar(title: Text("Edit Plan $localPlanId")),
            body: Center(
              child: Text(
                  "TODO: Buat halaman EditPlanScreen untuk ID: $localPlanId"),
            ),
          );
        },
      ),

    ],
    errorBuilder: (context, state) => const Scaffold(
      body: Center(
        child: Text(
          "Halaman tidak ditemukan",
          style: TextStyle(color: Colors.red, fontSize: 18),
        ),
      ),
    ),
  );
}