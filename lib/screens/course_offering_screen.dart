import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/app_colors.dart';
import '../core/app_dimensions.dart';
import '../core/app_text_styles.dart';
import '../cubit/course_offering_cubit.dart';
import '../widgets/screens/course_offering_card.dart';
import '../widgets/screens/empty_state_widget.dart';
import '../widgets/screens/error_state_widget.dart';
import '../widgets/screens/loading_state_widget.dart';
import '../widgets/search_bar_widget.dart';
import 'semester_workflow_screen.dart';

/// Course Offering Screen
/// Shows all opened/offered courses in each semester
/// Features: search in AppBar, semester filter chips, offering cards
class CourseOfferingScreen extends StatefulWidget {
  const CourseOfferingScreen({super.key});

  @override
  State<CourseOfferingScreen> createState() => _CourseOfferingScreenState();
}

class _CourseOfferingScreenState extends State<CourseOfferingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    context.read<CourseOfferingCubit>().loadOfferedCourses();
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

  void _onSearch(String query) {
    if (query.trim().isEmpty) {
      context.read<CourseOfferingCubit>().loadOfferedCourses();
    } else {
      context.read<CourseOfferingCubit>().searchOfferedCourses(query);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context),
          SliverToBoxAdapter(child: _buildSearchSection()),
          SliverToBoxAdapter(child: _buildSemesterFilterRow()),
          _buildOfferingsList(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const SemesterWorkflowScreen(),
            ),
          ).then((_) {
            // Refresh on return
            context.read<CourseOfferingCubit>().loadOfferedCourses();
          });
        },
        backgroundColor: AppColors.primaryBlue,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          'Initialize Semester',
          style: AppTextStyles.labelLarge.copyWith(color: Colors.white),
        ),
      ),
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
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh_rounded, color: Colors.white),
          onPressed: () {
            context.read<CourseOfferingCubit>().loadOfferedCourses();
          },
          tooltip: 'Refresh',
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 56, bottom: 16, right: 16),
        title: Text(
          'Course Offerings',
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
                  Icons.auto_stories_rounded,
                  size: 200,
                  color: Colors.white.withOpacity(0.1),
                ),
              ),
              // Stats bar at bottom
              Positioned(
                bottom: 44,
                left: 16,
                child: BlocBuilder<CourseOfferingCubit, CourseOfferingState>(
                  builder: (context, state) {
                    if (state is CourseOfferingLoaded) {
                      return Text(
                        '${state.offerings.length} courses offered',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Colors.white.withOpacity(0.8),
                        ),
                      );
                    }
                    return const SizedBox();
                  },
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
        hintText: 'Search by name, code, major...',
        onSearch: _onSearch,
      ),
    );
  }

  /// Horizontal semester filter chips
  Widget _buildSemesterFilterRow() {
    return BlocBuilder<CourseOfferingCubit, CourseOfferingState>(
      builder: (context, state) {
        if (state is! CourseOfferingLoaded ||
            state.availableSemesters.isEmpty) {
          return const SizedBox(height: AppDimensions.paddingMD);
        }

        final semesters = state.availableSemesters;
        final selected = state.selectedSemester;

        return Container(
          height: 52,
          margin: const EdgeInsets.only(top: AppDimensions.paddingMD),
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingMD),
            children: [
              // "All" chip
              Padding(
                padding: const EdgeInsets.only(right: AppDimensions.spaceSM),
                child: FilterChip(
                  label: const Text('All'),
                  selected: selected == null,
                  onSelected: (_) =>
                      context.read<CourseOfferingCubit>().clearFilter(),
                  backgroundColor: Colors.white,
                  selectedColor: AppColors.primaryBlue.withOpacity(0.15),
                  checkmarkColor: AppColors.primaryBlue,
                  labelStyle: AppTextStyles.labelMedium.copyWith(
                    color: selected == null
                        ? AppColors.primaryBlue
                        : AppColors.textLight,
                    fontWeight: selected == null
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                  side: BorderSide(
                    color: selected == null
                        ? AppColors.primaryBlue
                        : AppColors.border,
                  ),
                  elevation: selected == null ? 2 : 0,
                ),
              ),
              // Semester chips
              ...semesters.map((semester) {
                final isSelected = selected == semester;
                final color = _semesterColor(semester);
                return Padding(
                  padding:
                      const EdgeInsets.only(right: AppDimensions.spaceSM),
                  child: FilterChip(
                    label: Text(semester),
                    selected: isSelected,
                    onSelected: (_) => context
                        .read<CourseOfferingCubit>()
                        .filterBySemester(semester),
                    backgroundColor: Colors.white,
                    selectedColor: color.withOpacity(0.15),
                    checkmarkColor: color,
                    labelStyle: AppTextStyles.labelMedium.copyWith(
                      color: isSelected ? color : AppColors.textLight,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    side: BorderSide(
                      color: isSelected ? color : AppColors.border,
                    ),
                    elevation: isSelected ? 2 : 0,
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Color _semesterColor(String semester) {
    final s = semester.toUpperCase();
    if (s.contains('FALL')) return AppColors.primaryOrange;
    if (s.contains('SPRING')) return AppColors.accentGreen;
    return AppColors.secondaryPurple;
  }

  /// Main list of offering cards
  Widget _buildOfferingsList() {
    return BlocBuilder<CourseOfferingCubit, CourseOfferingState>(
      builder: (context, state) {
        if (state is CourseOfferingLoading) {
          return const SliverFillRemaining(
            child:
                LoadingStateWidget(message: 'Loading course offerings...'),
          );
        }

        if (state is CourseOfferingError) {
          return SliverFillRemaining(
            child: ErrorStateWidget(
              message: state.message,
              onRetry: () =>
                  context.read<CourseOfferingCubit>().loadOfferedCourses(),
            ),
          );
        }

        if (state is CourseOfferingLoaded) {
          if (state.offerings.isEmpty) {
            return SliverFillRemaining(
              child: EmptyStateWidget(
                icon: Icons.auto_stories_outlined,
                title: 'No offerings found',
                message: state.selectedSemester != null
                    ? 'No courses offered in ${state.selectedSemester}'
                    : 'No course offerings available',
                actionLabel: 'Clear Filter',
                onAction: () =>
                    context.read<CourseOfferingCubit>().clearFilter(),
              ),
            );
          }

          return SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.paddingMD,
              AppDimensions.paddingMD,
              AppDimensions.paddingMD,
              AppDimensions.paddingXL,
            ),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final offering = state.offerings[index];
                  return TweenAnimationBuilder<double>(
                    duration: Duration(milliseconds: 250 + (index * 40)),
                    tween: Tween(begin: 0.0, end: 1.0),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) {
                      return Transform.translate(
                        offset: Offset(0, 24 * (1 - value)),
                        child: Opacity(opacity: value, child: child),
                      );
                    },
                    child: CourseOfferingCard(offering: offering),
                  );
                },
                childCount: state.offerings.length,
              ),
            ),
          );
        }

        return const SliverToBoxAdapter(child: SizedBox());
      },
    );
  }
}
