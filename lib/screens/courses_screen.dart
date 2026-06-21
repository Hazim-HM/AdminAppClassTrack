import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/courses_cubit.dart';
import '../core/app_colors.dart';
import '../core/app_dimensions.dart';
import '../core/app_text_styles.dart';
import '../models/models.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/course_form_dialog.dart';
import '../widgets/screens/course_card.dart';
import '../widgets/screens/empty_state_widget.dart';
import '../widgets/screens/error_state_widget.dart';
import '../widgets/screens/loading_state_widget.dart';
import '../widgets/screens/delete_confirmation_dialog.dart';

/// Courses screen - displays and manages courses list
/// Refactored to use modular components for better maintainability
class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    context.read<CoursesCubit>().loadCourses();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context),
          SliverToBoxAdapter(child: _buildSearchSection()),
          _buildCoursesList(),
        ],
      ),
      floatingActionButton: _buildFAB(context),
    );
  }

  /// App bar with gradient background
  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 120,
      floating: false,
      pinned: true,
      backgroundColor: AppColors.primaryBlue,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          'Courses',
          style: AppTextStyles.headlineSmall.copyWith(color: Colors.white),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: AppColors.studentGradient,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -30,
                top: -30,
                child: Icon(
                  Icons.menu_book_rounded,
                  size: 200,
                  color: Colors.white.withOpacity(0.1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Search section with search bar
  Widget _buildSearchSection() {
    return Container(
      margin: const EdgeInsets.all(AppDimensions.paddingMD),
      padding: const EdgeInsets.all(AppDimensions.paddingMD),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: SearchBarWidget(
        hintText: 'Search courses by name, code, or department...',
        onSearch: (query) {
          if (query.isEmpty) {
            context.read<CoursesCubit>().loadCourses();
          } else {
            context.read<CoursesCubit>().searchCourses(query);
          }
        },
      ),
    );
  }

  /// Courses list with different states (loading, error, empty, loaded)
  Widget _buildCoursesList() {
    return BlocBuilder<CoursesCubit, CoursesState>(
      builder: (context, state) {
        // Loading state
        if (state is CoursesLoading) {
          return const SliverFillRemaining(
            child: LoadingStateWidget(message: 'Loading courses...'),
          );
        }

        // Error state
        if (state is CoursesError) {
          return SliverFillRemaining(
            child: ErrorStateWidget(
              message: state.message,
              onRetry: () => context.read<CoursesCubit>().loadCourses(),
            ),
          );
        }

        // Loaded state
        if (state is CoursesLoaded) {
          // Empty state
          if (state.courses.isEmpty) {
            return SliverFillRemaining(
              child: EmptyStateWidget(
                icon: Icons.menu_book_outlined,
                title: 'No courses found',
                message: 'Add your first course to get started',
                actionLabel: 'Add Course',
                onAction: () => _showCourseDialog(context),
              ),
            );
          }

          // List with courses
          return SliverPadding(
            padding:
                const EdgeInsets.symmetric(horizontal: AppDimensions.paddingMD),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final course = state.courses[index];
                  return TweenAnimationBuilder<double>(
                    duration: Duration(milliseconds: 300 + (index * 50)),
                    tween: Tween(begin: 0.0, end: 1.0),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) {
                      return Transform.translate(
                        offset: Offset(0, 20 * (1 - value)),
                        child: Opacity(opacity: value, child: child),
                      );
                    },
                    child: CourseCard(
                      course: course,
                      onTap: () => _showCourseDialog(context, course: course),
                      onEdit: () => _showCourseDialog(context, course: course),
                      onDelete: () => _confirmDelete(context, course),
                    ),
                  );
                },
                childCount: state.courses.length,
              ),
            ),
          );
        }

        return const SliverToBoxAdapter(child: SizedBox());
      },
    );
  }

  /// Floating action button to add new course
  Widget _buildFAB(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => _showCourseDialog(context),
      backgroundColor: AppColors.primaryBlue,
      elevation: 8,
      icon: const Icon(Icons.add_rounded),
      label: const Text('Add Course'),
    );
  }

  /// Show course form dialog (add/edit)
  void _showCourseDialog(BuildContext context, {Course? course}) {
    showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<CoursesCubit>(),
        child: CourseFormDialog(course: course),
      ),
    );
  }

  /// Confirm deletion of course
  void _confirmDelete(BuildContext context, Course course) {
    DeleteConfirmationDialog.show(
      context: context,
      title: 'Delete Course',
      itemName: course.courseName,
      entityType: 'course',
      onConfirm: () {
        context.read<CoursesCubit>().deleteCourse(course.courseCode);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${course.courseName} has been deleted'),
            backgroundColor: AppColors.accentGreen,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );
  }
}
