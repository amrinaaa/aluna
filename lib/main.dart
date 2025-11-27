import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:papb_project/core/router/appRouter.dart';

import 'package:papb_project/data/local/app_database.dart';
import 'package:papb_project/data/local/habit_dao.dart';
import 'package:papb_project/data/local/plan_dao.dart';
import 'package:papb_project/data/local/user_dao.dart';
import 'package:papb_project/data/local/journal_dao.dart';

import 'package:papb_project/data/remote/plan_remote.dart';
import 'package:papb_project/data/remote/auth_remote.dart';
import 'package:papb_project/data/remote/kategori_journal_remote.dart';

import 'package:papb_project/data/repositories/plan_repository.dart';
import 'package:papb_project/data/repositories/auth_repository.dart';
import 'package:papb_project/data/repositories/kategori_journal_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: "assets/config/.env");

  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AppDatabase>(
          create: (_) => AppDatabase(),
          dispose: (_, db) => db.close(),
        ),

        ProxyProvider<AppDatabase, PlanDao>(
          update: (_, db, __) => PlanDao(db),
        ),
        ProxyProvider<AppDatabase, HabitDao>(
          update: (_, db, __) => HabitDao(db),
        ),
        ProxyProvider<AppDatabase, UserDao>(
          update: (_, db, __) => UserDao(db),
        ),
        ProxyProvider<AppDatabase, JournalDao>(
          update: (_, db, __) => JournalDao(db),
        ),

        Provider<PlanApi>( create: (_) => PlanApi() ),
        Provider<AuthApi>( create: (_) => AuthApi() ),
        Provider<CategoryApi>( create: (_) => CategoryApi() ),

        ProxyProvider3<PlanApi, PlanDao, HabitDao, PlanRepository>(
          update: (_, planApi, planDao, habitDao, __) =>
              PlanRepository(planApi, planDao, habitDao),
        ),
        ProxyProvider2<AuthApi, UserDao, AuthRepository>(
          update: (_, authApi, userDao, __) => AuthRepository(authApi, userDao),
        ),
        ProxyProvider2<CategoryApi, JournalDao, CategoryRepository>(
          update: (_, categoryApi, journalDao, __) =>
              CategoryRepository(categoryApi, journalDao),
        ),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        routerConfig: AppRouter.router,
      ),
    );
  }
}

