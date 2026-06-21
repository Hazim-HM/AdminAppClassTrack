import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/departments_cubit.dart';
import '../core/app_colors.dart';
import '../core/app_dimensions.dart';
import '../core/app_text_styles.dart';
import '../models/models.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/department_form_dialog.dart';
import '../widgets/screens/department_card.dart';
import '../widgets/screens/empty_state_widget.dart';
import '../widgets/screens/error_state_widget.dart';
import '../widgets/screens/loading_state_widget.dart';
import '../widgets/screens/delete_confirmation_dialog.dart';

/// Departments screen - displays and manages departments list
/// Refactored to use modular components for better maintainability
class DepartmentsScreen extends StatefulWidget {
  const DepartmentsScreen({super.key});

  @override
  State<DepartmentsScreen> createState() => _DepartmentsScreenState();
}

class _DepartmentsScreenState extends State<DepartmentsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    context.read<DepartmentsCubit>().loadDepartments();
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
          _buildDepartmentsList(),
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
          'Departments',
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
                  Icons.business_rounded,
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
        hintText: 'Search departments by name or code...',
        onSearch: (query) {
          if (query.isEmpty) {
            context.read<DepartmentsCubit>().loadDepartments();
          } else {
            context.read<DepartmentsCubit>().searchDepartments(query);
          }
        },
      ),
    );
  }

  /// Departments list with different states (loading, error, empty, loaded)
  Widget _buildDepartmentsList() {
    return BlocBuilder<DepartmentsCubit, DepartmentsState>(
      builder: (context, state) {
        // Loading state
        if (state is DepartmentsLoading) {
          return const SliverFillRemaining(
            child: LoadingStateWidget(message: 'Loading departments...'),
          );
        }

        // Error state
        if (state is DepartmentsError) {
          return SliverFillRemaining(
            child: ErrorStateWidget(
              message: state.message,
              onRetry: () => context.read<DepartmentsCubit>().loadDepartments(),
            ),
          );
        }

        // Loaded state
        if (state is DepartmentsLoaded) {
          // Empty state
          if (state.departments.isEmpty) {
            return SliverFillRemaining(
              child: EmptyStateWidget(
                icon: Icons.business_outlined,
                title: 'No departments found',
                message: 'Add your first department to get started',
                actionLabel: 'Add Department',
                onAction: () => _showDepartmentDialog(context),
              ),
            );
          }

          // List with departments
          return SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingMD),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final department = state.departments[index];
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
                    child: DepartmentCard(
                      department: department,
                      onTap: () => _showDepartmentDialog(context, department: department),
                      onEdit: () => _showDepartmentDialog(context, department: department),
                      onDelete: () => _confirmDelete(context, department),
                    ),
                  );
                },
                childCount: state.departments.length,
              ),
            ),
          );
        }

        return const SliverToBoxAdapter(child: SizedBox());
      },
    );
  }

  /// Floating action button to add new department
  Widget _buildFAB(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => _showDepartmentDialog(context),
      backgroundColor: AppColors.primaryBlue,
      elevation: 8,
      icon: const Icon(Icons.add_rounded),
      label: const Text('Add Department'),
    );
  }

  /// Show department form dialog (add/edit)
  void _showDepartmentDialog(BuildContext context, {Department? department}) {
    showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<DepartmentsCubit>(),
        child: DepartmentFormDialog(department: department),
      ),
    );
  }

  /// Confirm deletion of department
  void _confirmDelete(BuildContext context, Department department) {
    DeleteConfirmationDialog.show(
      context: context,
      title: 'Delete Department',
      itemName: department.title,
      entityType: 'department',
      onConfirm: () {
        context.read<DepartmentsCubit>().deleteDepartment(department.depCode);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${department.title} has been deleted'),
            backgroundColor: AppColors.accentGreen,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );
  }
}
