// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import '../core/app_colors.dart';
// import '../core/app_dimensions.dart';
// import '../core/constants.dart';
// import '../widgets/dashboard_header.dart';
// import '../widgets/dashboard_card.dart';
// import '../widgets/screens/dashboard_analytics_button.dart';
// import 'students_screen.dart';
// import 'faculty_screen.dart';
// import 'ta_screen.dart';
// import 'courses_screen.dart';
// import 'departments_screen.dart';

// /// Home screen - Main dashboard displaying entity counts and navigation
// /// Refactored to use modular components for better maintainability
// class HomeScreen extends StatefulWidget {
//   const HomeScreen({super.key});

//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
//   late AnimationController _fadeController;
//   late AnimationController _slideController;
//   late Animation<double> _fadeAnimation;
//   late Animation<Offset> _slideAnimation;

//   bool _isLoading = true;
//   Map<String, int> _counts = {
//     'students': 0,
//     'faculty': 0,
//     'tas': 0,
//     'courses': 0,
//     'departments': 0,
//   };

//   @override
//   void initState() {
//     super.initState();
//     _initializeAnimations();
//     _loadCounts();
//   }

//   /// Initialize fade and slide animations
//   void _initializeAnimations() {
//     _fadeController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );
//     _slideController = AnimationController(
//       duration: const Duration(milliseconds: 600),
//       vsync: this,
//     );

//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
//     );

//     _slideAnimation = Tween<Offset>(
//       begin: const Offset(0, 0.3),
//       end: Offset.zero,
//     ).animate(
//       CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
//     );

//     _fadeController.forward();
//     _slideController.forward();
//   }

//   /// Load entity counts from database
//   Future<void> _loadCounts() async {
//     setState(() => _isLoading = true);
//     try {
//       final studentsCount =
//           await supabase.from('student').select('studentid').count();
//       final facultyCount =
//           await supabase.from('faculty').select('facultysnn').count();
//       final tasCount = await supabase.from('ta').select('tasnn').count();
//       final coursesCount =
//           await supabase.from('course').select('coursecode').count();
//       final departmentsCount =
//           await supabase.from('department').select('depcode').count();

//       setState(() {
//         _counts = {
//           'students': studentsCount.count,
//           'faculty': facultyCount.count,
//           'tas': tasCount.count,
//           'courses': coursesCount.count,
//           'departments': departmentsCount.count,
//         };
//         _isLoading = false;
//       });
//     } catch (e) {
//       setState(() => _isLoading = false);
//       if (mounted) {
//         _showErrorSnackBar('Error loading counts: $e');
//       }
//     }
//   }

//   /// Show error message snackbar
//   void _showErrorSnackBar(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: AppColors.accentRed,
//         behavior: SnackBarBehavior.floating,
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _fadeController.dispose();
//     _slideController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         decoration: _buildGradientBackground(),
//         child: SafeArea(
//           child: FadeTransition(
//             opacity: _fadeAnimation,
//             child: SlideTransition(
//               position: _slideAnimation,
//               child: Padding(
//                 padding: const EdgeInsets.all(AppDimensions.paddingLG),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildHeader(),
//                     const SizedBox(height: AppDimensions.spaceXL),
//                     Expanded(child: _buildDashboardGrid()),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   /// Build header with title and analytics button
//   Widget _buildHeader() {
//     return const Row(
//       children: [
//         Expanded(
//           child: DashboardHeader(
//             title: 'Admin Dashboard',
//             subtitle: 'Manage university data with ease',
//           ),
//         ),
//         SizedBox(width: AppDimensions.spaceMD),
//         DashboardAnalyticsButton(),
//       ],
//     );
//   }

//   /// Build gradient background
//   BoxDecoration _buildGradientBackground() {
//     return BoxDecoration(
//       gradient: LinearGradient(
//         begin: Alignment.topLeft,
//         end: Alignment.bottomRight,
//         colors: [
//           const Color(0xFFF8FAFC),
//           const Color(0xFFF1F5F9),
//           const Color(0xFFE2E8F0).withOpacity(0.5),
//         ],
//       ),
//     );
//   }

//   /// Build dashboard grid with entity cards
//   Widget _buildDashboardGrid() {
//     if (_isLoading) {
//       return Center(
//         child: CircularProgressIndicator(
//           valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryBlue),
//         ),
//       );
//     }

//     final numberFormat = NumberFormat('#,###');
//     final cards = _buildCardDataList(numberFormat);

//     return RefreshIndicator(
//       onRefresh: _loadCounts,
//       color: AppColors.primaryBlue,
//       child: ListView.builder(
//         itemCount: cards.length,
//         padding: const EdgeInsets.only(bottom: AppDimensions.paddingLG),
//         itemBuilder: (context, index) => _buildAnimatedCard(cards[index], index),
//       ),
//     );
//   }

//   /// Build list of card data
//   List<_CardData> _buildCardDataList(NumberFormat numberFormat) {
//     return [
//       _CardData(
//         'Students',
//         Icons.school_rounded,
//         AppColors.studentGradient,
//         numberFormat.format(_counts['students'] ?? 0),
//         const StudentsScreen(),
//       ),
//       _CardData(
//         'Faculty',
//         Icons.person_rounded,
//         AppColors.studentGradient,
//         numberFormat.format(_counts['faculty'] ?? 0),
//         const FacultyScreen(),
//       ),
//       _CardData(
//         'Teaching Assistants',
//         Icons.people_rounded,
//         AppColors.studentGradient,
//         numberFormat.format(_counts['tas'] ?? 0),
//         const TAScreen(),
//       ),
//       _CardData(
//         'Courses',
//         Icons.menu_book_rounded,
//         AppColors.studentGradient,
//         numberFormat.format(_counts['courses'] ?? 0),
//         const CoursesScreen(),
//       ),
//       _CardData(
//         'Departments',
//         Icons.business_rounded,
//         AppColors.studentGradient,
//         numberFormat.format(_counts['departments'] ?? 0),
//         const DepartmentsScreen(),
//       ),
//     ];
//   }

//   /// Build animated card with transition
//   Widget _buildAnimatedCard(_CardData cardData, int index) {
//     return TweenAnimationBuilder<double>(
//       duration: Duration(milliseconds: 400 + (index * 100)),
//       tween: Tween(begin: 0.0, end: 1.0),
//       curve: Curves.easeOutBack,
//       builder: (context, value, child) {
//         return Transform.translate(
//           offset: Offset(0, 20 * (1 - value)),
//           child: Opacity(
//             opacity: value.clamp(0.0, 1.0),
//             child: child,
//           ),
//         );
//       },
//       child: Padding(
//         padding: const EdgeInsets.only(bottom: AppDimensions.spaceMD),
//         child: DashboardCard(
//           title: cardData.title,
//           icon: cardData.icon,
//           gradientColors: cardData.gradientColors,
//           count: cardData.count,
//           onTap: () => _navigateTo(cardData.screen),
//         ),
//       ),
//     );
//   }

//   /// Navigate to screen with custom animation
//   void _navigateTo(Widget screen) async {
//     await Navigator.push(
//       context,
//       PageRouteBuilder(
//         pageBuilder: (context, animation, secondaryAnimation) => screen,
//         transitionsBuilder: (context, animation, secondaryAnimation, child) {
//           const begin = Offset(1.0, 0.0);
//           const end = Offset.zero;
//           const curve = Curves.easeInOutCubic;
//           var tween =
//               Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
//           var offsetAnimation = animation.drive(tween);
//           return SlideTransition(position: offsetAnimation, child: child);
//         },
//         transitionDuration: const Duration(milliseconds: 400),
//       ),
//     );
//     // Reload counts when returning from a screen
//     _loadCounts();
//   }
// }

// /// Internal card data model
// class _CardData {
//   final String title;
//   final IconData icon;
//   final List<Color> gradientColors;
//   final String count;
//   final Widget screen;

//   _CardData(
//     this.title,
//     this.icon,
//     this.gradientColors,
//     this.count,
//     this.screen,
//   );
// }
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../core/app_colors.dart';
import '../core/app_dimensions.dart';
import '../core/constants.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/screens/dashboard_analytics_button.dart';
import 'students_screen.dart';
import 'faculty_screen.dart';
import 'ta_screen.dart';
import 'courses_screen.dart';
import 'departments_screen.dart';
import 'course_offering_screen.dart';
import '../cubit/course_offering_cubit.dart';

/// Home screen - Main dashboard displaying entity counts and navigation
/// Refactored to use modular components for better maintainability
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  bool _isLoading = true;
  Map<String, int> _counts = {
    'students': 0,
    'faculty': 0,
    'tas': 0,
    'courses': 0,
    'departments': 0,
  };

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadCounts();
  }

  /// Initialize fade and slide animations
  void _initializeAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );

    _fadeController.forward();
    _slideController.forward();
  }

  /// Load entity counts from database
  Future<void> _loadCounts() async {
    setState(() => _isLoading = true);
    try {
      final studentsCount =
          await supabase.from('student').select('studentid').count();
      final facultyCount =
          await supabase.from('faculty').select('facultysnn').count();
      final tasCount = await supabase.from('ta').select('tasnn').count();
      final coursesCount =
          await supabase.from('course').select('coursecode').count();
      final departmentsCount =
          await supabase.from('department').select('depcode').count();

      setState(() {
        _counts = {
          'students': studentsCount.count,
          'faculty': facultyCount.count,
          'tas': tasCount.count,
          'courses': coursesCount.count,
          'departments': departmentsCount.count,
        };
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        _showErrorSnackBar('Error loading counts: $e');
      }
    }
  }

  /// Show error message snackbar
  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.accentRed,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: _buildGradientBackground(),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.paddingLG),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: AppDimensions.spaceXL),
                    Expanded(child: _buildDashboardGrid()),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Build header with title and analytics button
  Widget _buildHeader() {
    return const Row(
      children: [
        Expanded(
          child: DashboardHeader(
            title: 'Admin Dashboard',
            subtitle: 'Manage university data with ease',
          ),
        ),
        SizedBox(width: AppDimensions.spaceMD),
        DashboardAnalyticsButton(),
      ],
    );
  }

  /// Build gradient background
  BoxDecoration _buildGradientBackground() {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          const Color(0xFFF8FAFC),
          const Color(0xFFF1F5F9),
          const Color(0xFFE2E8F0).withOpacity(0.5),
        ],
      ),
    );
  }

  /// Build dashboard grid with entity cards
  Widget _buildDashboardGrid() {
    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryBlue),
        ),
      );
    }

    final numberFormat = NumberFormat('#,###');
    final cards = _buildCardDataList(numberFormat);

    return RefreshIndicator(
      onRefresh: _loadCounts,
      color: AppColors.primaryBlue,
      child: ListView.builder(
        itemCount: cards.length,
        padding: const EdgeInsets.only(bottom: AppDimensions.paddingLG),
        itemBuilder: (context, index) => _buildAnimatedCard(cards[index], index),
      ),
    );
  }

  /// Build list of card data
  List<_CardData> _buildCardDataList(NumberFormat numberFormat) {
    return [
      _CardData(
        'Students',
        Icons.school_rounded,
        AppColors.studentGradient,
        numberFormat.format(_counts['students'] ?? 0),
        const StudentsScreen(),
      ),
      _CardData(
        'Faculty',
        Icons.person_rounded,
        AppColors.studentGradient,
        numberFormat.format(_counts['faculty'] ?? 0),
        const FacultyScreen(),
      ),
      _CardData(
        'Teaching Assistants',
        Icons.people_rounded,
        AppColors.studentGradient,
        numberFormat.format(_counts['tas'] ?? 0),
        const TAScreen(),
      ),
      _CardData(
        'Courses',
        Icons.menu_book_rounded,
        AppColors.studentGradient,
        numberFormat.format(_counts['courses'] ?? 0),
        const CoursesScreen(),
      ),
      _CardData(
        'Departments',
        Icons.business_rounded,
        AppColors.studentGradient,
        numberFormat.format(_counts['departments'] ?? 0),
        const DepartmentsScreen(),
      ),
      _CardData(
        'Course Offerings',
        Icons.auto_stories_rounded,
        [Color(0xFF6366F1), Color(0xFF8B5CF6)],
        'Semester',
        BlocProvider(
          create: (_) => CourseOfferingCubit(),
          child: const CourseOfferingScreen(),
        ),
      ),
    ];
  }

  /// Build animated card with transition
  Widget _buildAnimatedCard(_CardData cardData, int index) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 400 + (index * 100)),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(
            opacity: value.clamp(0.0, 1.0),
            child: child,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppDimensions.spaceMD),
        child: DashboardCard(
          title: cardData.title,
          icon: cardData.icon,
          gradientColors: cardData.gradientColors,
          count: cardData.count,
          onTap: () => _navigateTo(cardData.screen),
        ),
      ),
    );
  }

  /// Navigate to screen with custom animation
  void _navigateTo(Widget screen) async {
    await Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => screen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOutCubic;
          var tween =
              Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
          var offsetAnimation = animation.drive(tween);
          return SlideTransition(position: offsetAnimation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
    // Reload counts when returning from a screen
    _loadCounts();
  }
}

/// Internal card data model
class _CardData {
  final String title;
  final IconData icon;
  final List<Color> gradientColors;
  final String count;
  final Widget screen;

  _CardData(
    this.title,
    this.icon,
    this.gradientColors,
    this.count,
    this.screen,
  );
}
