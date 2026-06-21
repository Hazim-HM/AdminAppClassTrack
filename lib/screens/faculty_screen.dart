import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/faculty_cubit.dart';
import '../core/app_colors.dart';
import '../core/app_dimensions.dart';
import '../core/app_text_styles.dart';
import '../models/models.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/faculty_form_dialog.dart';
import '../widgets/screens/faculty_card.dart';
import '../widgets/screens/empty_state_widget.dart';
import '../widgets/screens/error_state_widget.dart';
import '../widgets/screens/loading_state_widget.dart';
import '../widgets/screens/delete_confirmation_dialog.dart';

/// Faculty screen - displays and manages faculty members list
/// Refactored to use modular components for better maintainability
class FacultyScreen extends StatefulWidget {
  const FacultyScreen({super.key});

  @override
  State<FacultyScreen> createState() => _FacultyScreenState();
}

class _FacultyScreenState extends State<FacultyScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    context.read<FacultyCubit>().loadFaculty();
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
          _buildFacultyList(),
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
          'Faculty Members',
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
                  Icons.person_rounded,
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
        hintText: 'Search faculty by name, SSN, or department...',
        onSearch: (query) {
          if (query.isEmpty) {
            context.read<FacultyCubit>().loadFaculty();
          } else {
            context.read<FacultyCubit>().searchFaculty(query);
          }
        },
      ),
    );
  }

  /// Faculty list with different states (loading, error, empty, loaded)
  Widget _buildFacultyList() {
    return BlocBuilder<FacultyCubit, FacultyState>(
      builder: (context, state) {
        // Loading state
        if (state is FacultyLoading) {
          return const SliverFillRemaining(
            child: LoadingStateWidget(message: 'Loading faculty...'),
          );
        }

        // Error state
        if (state is FacultyError) {
          return SliverFillRemaining(
            child: ErrorStateWidget(
              message: state.message,
              onRetry: () => context.read<FacultyCubit>().loadFaculty(),
            ),
          );
        }

        // Loaded state
        if (state is FacultyLoaded) {
          // Empty state
          if (state.faculty.isEmpty) {
            return SliverFillRemaining(
              child: EmptyStateWidget(
                icon: Icons.person_outline,
                title: 'No faculty members found',
                message: 'Add your first faculty member to get started',
                actionLabel: 'Add Faculty',
                onAction: () => _showFacultyDialog(context),
              ),
            );
          }

          // List with faculty
          return SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingMD),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final faculty = state.faculty[index];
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
                    child: FacultyCard(
                      faculty: faculty,
                      onTap: () => _showFacultyDialog(context, faculty: faculty),
                      onEdit: () => _showFacultyDialog(context, faculty: faculty),
                      onDelete: () => _confirmDelete(context, faculty),
                    ),
                  );
                },
                childCount: state.faculty.length,
              ),
            ),
          );
        }

        return const SliverToBoxAdapter(child: SizedBox());
      },
    );
  }

  /// Floating action button to add new faculty
  Widget _buildFAB(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => _showFacultyDialog(context),
      backgroundColor: AppColors.primaryBlue,
      elevation: 8,
      icon: const Icon(Icons.add_rounded),
      label: const Text('Add Faculty'),
    );
  }

  /// Show faculty form dialog (add/edit)
  void _showFacultyDialog(BuildContext context, {Faculty? faculty}) {
    showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<FacultyCubit>(),
        child: FacultyFormDialog(faculty: faculty),
      ),
    );
  }

  /// Confirm deletion of faculty member
  void _confirmDelete(BuildContext context, Faculty faculty) {
    DeleteConfirmationDialog.show(
      context: context,
      title: 'Delete Faculty',
      itemName: 'Dr. ${faculty.fullName}',
      entityType: 'faculty',
      onConfirm: () {
        context.read<FacultyCubit>().deleteFaculty(faculty.facultysnn!);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Dr. ${faculty.fullName} has been deleted'),
            backgroundColor: AppColors.accentGreen,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );
  }
}
