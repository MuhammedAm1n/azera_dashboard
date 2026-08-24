import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/theme/app_colors.dart';
import 'features/dashboard/view/main_layout.dart';
import 'features/auth/cubit/auth_cubit.dart';
import 'features/auth/repository/auth_repository.dart';
import 'features/auth/view/login_screen.dart';
import 'features/dashboard/cubit/course_cubit.dart';
import 'features/dashboard/cubit/dashboard_cubit.dart';
import 'features/dashboard/cubit/request_cubit.dart';
import 'features/dashboard/cubit/student_cubit.dart';
import 'features/dashboard/cubit/university_cubit.dart';
import 'features/dashboard/repository/course_repository.dart';
import 'features/dashboard/repository/dashboard_repository.dart';
import 'features/dashboard/repository/request_repository.dart';
import 'features/dashboard/repository/student_repository.dart';
import 'features/dashboard/repository/university_repository.dart';
import 'features/dashboard/repository/quiz_repository.dart';
import 'features/dashboard/cubit/quiz_cubit.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.web);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit(repository: AuthRepository())),
        BlocProvider(
          create: (_) => UniversityCubit(repository: UniversityRepository()),
        ),
        BlocProvider(
          create: (_) => CourseCubit(repository: CourseRepository()),
        ),
        BlocProvider(
          create: (_) => StudentCubit(repository: StudentRepository()),
        ),
        BlocProvider(
          create: (_) => RequestCubit(repository: RequestRepository()),
        ),
        BlocProvider(
          create: (_) => DashboardCubit(repository: DashboardRepository()),
        ),
        BlocProvider(create: (_) => QuizCubit(repository: QuizRepository())),
      ],
      child: MaterialApp(
        title: 'AzEra Dashboard',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            brightness: Brightness.light,
          ),
          scaffoldBackgroundColor: AppColors.background,
          textTheme: GoogleFonts.cairoTextTheme(),
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.surface,
            elevation: 0,
            scrolledUnderElevation: 0,
            titleTextStyle: TextStyle(
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w800,
              fontSize: 18,
              color: AppColors.textPrimary,
            ),
          ),
          switchTheme: SwitchThemeData(
            thumbColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected)
                  ? AppColors.primary
                  : Colors.white,
            ),
            trackColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected)
                  ? AppColors.primary.withValues(alpha: 0.4)
                  : AppColors.border,
            ),
          ),
          dividerTheme: const DividerThemeData(
            color: AppColors.border,
            space: 1,
          ),
        ),
        builder: (context, child) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: child!,
          );
        },
        home: StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              );
            }
            if (snapshot.hasData && snapshot.data != null) {
              return const MainLayout();
            }
            return const LoginScreen();
          },
        ),
      ),
    );
  }
}
