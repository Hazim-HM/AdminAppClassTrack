import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/constants.dart';
import 'core/app_themes.dart';
import 'cubit/course_offering_cubit.dart';
import 'cubit/courses_cubit.dart';
import 'cubit/departments_cubit.dart';
import 'cubit/faculty_cubit.dart';
import 'cubit/students_cubit.dart';
import 'cubit/ta_cubit.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => StudentsCubit()),
        BlocProvider(create: (_) => FacultyCubit()),
        BlocProvider(create: (_) => TACubit()),
        BlocProvider(create: (_) => CoursesCubit()),
        BlocProvider(create: (_) => DepartmentsCubit()),
        BlocProvider(create: (_) => CourseOfferingCubit()),
      ],
      child: MaterialApp(
        title: 'Admin Dashboard',
        debugShowCheckedModeBanner: false,
        theme: AppThemes.light,
        darkTheme: AppThemes.dark,
        themeMode: ThemeMode.light,
        home: const HomeScreen(),
      ),
    );
  }
}
