import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/ta_cubit.dart';
import '../core/app_colors.dart';
import '../core/app_dimensions.dart';
import '../core/app_text_styles.dart';
import '../models/models.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/ta_form_dialog.dart';
import '../widgets/screens/ta_card.dart';
import '../widgets/screens/empty_state_widget.dart';
import '../widgets/screens/error_state_widget.dart';
import '../widgets/screens/loading_state_widget.dart';
import '../widgets/screens/delete_confirmation_dialog.dart';

/// Teacher Assistants screen - displays and manages TAs list
/// Refactored to use modular components for better maintainability
class TAScreen extends StatefulWidget {
  const TAScreen({super.key});

  @override
  State<TAScreen> createState() => _TAScreenState();
}

class _TAScreenState extends State<TAScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    context.read<TACubit>().loadTAs();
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
          _buildTAList(),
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
          'Teacher Assistants',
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
                  Icons.people_rounded,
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
        hintText: 'Search Teacher Assistants by name, SSN, or department...',
        onSearch: (query) {
          if (query.isEmpty) {
            context.read<TACubit>().loadTAs();
          } else {
            context.read<TACubit>().searchTAs(query);
          }
        },
      ),
    );
  }

  /// TA list with different states (loading, error, empty, loaded)
  Widget _buildTAList() {
    return BlocBuilder<TACubit, TAState>(
      builder: (context, state) {
        // Loading state
        if (state is TALoading) {
          return const SliverFillRemaining(
            child: LoadingStateWidget(message: 'Loading Teacher Assistants...'),
          );
        }

        // Error state
        if (state is TAError) {
          return SliverFillRemaining(
            child: ErrorStateWidget(
              message: state.message,
              onRetry: () => context.read<TACubit>().loadTAs(),
            ),
          );
        }

        // Loaded state
        if (state is TALoaded) {
          // Empty state
          if (state.tas.isEmpty) {
            return SliverFillRemaining(
              child: EmptyStateWidget(
                icon: Icons.people_outline_rounded,
                title: 'No Teacher Assistants found',
                message: 'Add your first Teacher Assistant to get started',
                actionLabel: 'Add TA',
                onAction: () => _showTADialog(context),
              ),
            );
          }

          // List with TAs
          return SliverPadding(
            padding:
                const EdgeInsets.symmetric(horizontal: AppDimensions.paddingMD),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final ta = state.tas[index];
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
                    child: TACard(
                      ta: ta,
                      onTap: () => _showTADialog(context, ta: ta),
                      onEdit: () => _showTADialog(context, ta: ta),
                      onDelete: () => _confirmDelete(context, ta),
                    ),
                  );
                },
                childCount: state.tas.length,
              ),
            ),
          );
        }

        return const SliverToBoxAdapter(child: SizedBox());
      },
    );
  }

  /// Floating action button to add new TA
  Widget _buildFAB(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => _showTADialog(context),
      backgroundColor: AppColors.primaryBlue,
      elevation: 8,
      icon: const Icon(Icons.add_rounded),
      label: const Text('Add TA'),
    );
  }

  /// Show TA form dialog (add/edit)
  void _showTADialog(BuildContext context, {TA? ta}) {
    showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<TACubit>(),
        child: TAFormDialog(ta: ta),
      ),
    );
  }

  /// Confirm deletion of TA
  void _confirmDelete(BuildContext context, TA ta) {
    DeleteConfirmationDialog.show(
      context: context,
      title: 'Delete Teacher Assistant',
      itemName: ta.fullName,
      entityType: 'teacher assistant',
      onConfirm: () {
        context.read<TACubit>().deleteTA(ta.tasnn);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${ta.fullName} has been deleted'),
            backgroundColor: AppColors.accentGreen,
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );
  }
}
