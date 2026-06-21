import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/students_cubit.dart';
import '../core/app_colors.dart';
import '../core/app_dimensions.dart';
import '../core/app_text_styles.dart';
import '../models/models.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/student_form_dialog.dart';
import '../widgets/screens/student_card.dart';
import '../widgets/screens/empty_state_widget.dart';
import '../widgets/screens/error_state_widget.dart';
import '../widgets/screens/loading_state_widget.dart';
import '../widgets/screens/delete_confirmation_dialog.dart';

/// Students screen - displays and manages student list
/// Refactored to use modular components for better maintainability
class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    context.read<StudentsCubit>().loadStudents();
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
          _buildStudentsList(),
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
          'Students',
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
                  Icons.school_rounded,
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
        hintText: 'Search students by name, ID, or email...',
        onSearch: (query) {
          if (query.isEmpty) {
            context.read<StudentsCubit>().loadStudents();
          } else {
            context.read<StudentsCubit>().searchStudents(query);
          }
        },
      ),
    );
  }

  /// Students list with different states (loading, error, empty, loaded)
  Widget _buildStudentsList() {
    return BlocBuilder<StudentsCubit, StudentsState>(
      builder: (context, state) {
        // Loading state
        if (state is StudentsLoading) {
          return const SliverFillRemaining(
            child: LoadingStateWidget(message: 'Loading students...'),
          );
        }

        // Error state
        if (state is StudentsError) {
          return SliverFillRemaining(
            child: ErrorStateWidget(
              message: state.message,
              onRetry: () => context.read<StudentsCubit>().loadStudents(),
            ),
          );
        }

        // Loaded state
        if (state is StudentsLoaded) {
          // Empty state
          if (state.students.isEmpty) {
            return SliverFillRemaining(
              child: EmptyStateWidget(
                icon: Icons.school_outlined,
                title: 'No students found',
                message: 'Add your first student to get started',
                actionLabel: 'Add Student',
                onAction: () => _showStudentDialog(context),
              ),
            );
          }

          // List with students
          return SliverPadding(
            padding:
                const EdgeInsets.symmetric(horizontal: AppDimensions.paddingMD),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final student = state.students[index];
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
                    child: StudentCard(
                      student: student,
                      onTap: () =>
                          _showStudentDialog(context, student: student),
                      onEdit: () =>
                          _showStudentDialog(context, student: student),
                      onDelete: () => _confirmDelete(context, student),
                    ),
                  );
                },
                childCount: state.students.length,
              ),
            ),
          );
        }

        return const SliverToBoxAdapter(child: SizedBox());
      },
    );
  }

  /// Floating action button to add new student
  Widget _buildFAB(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => _showStudentDialog(context),
      backgroundColor: AppColors.primaryBlue,
      elevation: 8,
      icon: const Icon(Icons.add_rounded),
      label: const Text('Add Student'),
    );
  }

  /// Show student form dialog (add/edit)
  void _showStudentDialog(BuildContext context, {Student? student}) {
    if (student != null) {
      // If editing existing student, show form directly
      showDialog(
        context: context,
        builder: (_) => BlocProvider.value(
          value: context.read<StudentsCubit>(),
          child: StudentFormDialog(student: student),
        ),
      );
    } else {
      // If adding new student, show type selection first
      _showStudentTypeSelection(context);
    }
  }

  /// Show student type selection dialog
  void _showStudentTypeSelection(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          padding: const EdgeInsets.all(32),
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: AppColors.studentGradient,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.person_add_alt_1_rounded,
                  size: 48,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Select Student Type',
                style: AppTextStyles.titleLarge.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Choose how to register this student',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textLight,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              // NewComer Button
              _buildTypeButton(
                context: context,
                icon: Icons.school_rounded,
                title: 'NewComer',
                subtitle: 'Fresh student starting from level 1',
                gradient: AppColors.studentGradient,
                onTap: () {
                  Navigator.pop(context);
                  showDialog(
                    context: context,
                    builder: (_) => BlocProvider.value(
                      value: context.read<StudentsCubit>(),
                      child: const StudentFormDialog(
                        student: null,
                        studentType: 'NewComer',
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              // Transferred Button
              _buildTypeButton(
                context: context,
                icon: Icons.sync_alt_rounded,
                title: 'Transferred',
                subtitle: 'Student transferring from another institution',
                gradient: [
                  const Color(0xFF6B93FF),
                  const Color(0xFF8BA9FF),
                ],
                onTap: () {
                  Navigator.pop(context);
                  showDialog(
                    context: context,
                    builder: (_) => BlocProvider.value(
                      value: context.read<StudentsCubit>(),
                      child: const StudentFormDialog(
                        student: null,
                        studentType: 'Transferred',
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeButton({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required List<Color> gradient,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: gradient),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: gradient[0].withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.white.withOpacity(0.8),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  /// Confirm deletion of student
  void _confirmDelete(BuildContext context, Student student) {
    DeleteConfirmationDialog.show(
      context: context,
      title: 'Delete Student',
      itemName: student.fullName,
      entityType: 'student',
      onConfirm: () {
        context.read<StudentsCubit>().deleteStudent(student.studentid!);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${student.fullName} has been deleted'),
            backgroundColor: AppColors.accentGreen,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );
  }
}
