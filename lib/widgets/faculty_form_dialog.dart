import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/faculty_cubit.dart';
import '../models/models.dart';
import '../utils/email_generator.dart';
import '../core/app_colors.dart';
import '../core/app_dimensions.dart';
import 'common_form_fields.dart';
import 'form_dialog_header.dart';
import 'form_dialog_actions.dart';

class FacultyFormDialog extends StatefulWidget {
  final Faculty? faculty;

  const FacultyFormDialog({super.key, this.faculty});

  @override
  State<FacultyFormDialog> createState() => _FacultyFormDialogState();
}

class _FacultyFormDialogState extends State<FacultyFormDialog>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _ssnController;
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _depCodeController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _ssnController = TextEditingController(
      text: widget.faculty?.facultysnn ?? '',
    );
    _nameController = TextEditingController(
      text: widget.faculty?.fullName ?? '',
    );
    _emailController = TextEditingController(text: widget.faculty?.email ?? '');
    _depCodeController = TextEditingController(
      text: widget.faculty?.depCode ?? '',
    );

    // Auto-generate email when name changes
    _nameController.addListener(_generateEmail);

    // Setup animations
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
        parent: _animationController, curve: Curves.easeOutCubic));

    _animationController.forward();
  }

  void _generateEmail() {
    // Auto-generate email for both new and existing faculty when name changes
    if (_nameController.text.isNotEmpty) {
      _emailController.text =
          EmailGenerator.generateFacultyEmail(_nameController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.faculty != null;

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusLG + 8),
          ),
          elevation: AppDimensions.elevationXL,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppDimensions.radiusLG + 8),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white,
                  AppColors.studentGradient[0].withOpacity(0.02),
                ],
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FormDialogHeader(
                  title:
                      isEdit ? 'Edit Faculty Member' : 'Add New Faculty Member',
                  subtitle: isEdit
                      ? 'Update faculty information'
                      : 'Email auto-generated',
                  icon: Icons.person_rounded,
                  onClose: () => Navigator.pop(context),
                ),
                _buildForm(),
                FormDialogActions(
                  onCancel: () => Navigator.pop(context),
                  onSubmit: _submit,
                  submitText: isEdit ? 'Update' : 'Create',
                  isEdit: isEdit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingLG),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FormFieldWidgets.buildTextField(
              controller: _ssnController,
              label: 'Faculty SSN',
              icon: Icons.badge_outlined,
              hint: 'Enter 14-digit SSN',
              maxLength: 14,
              validator: (v) {
                if (v?.isEmpty ?? true) return 'SSN is required';
                if (v!.length != 14) return 'SSN must be 14 digits';
                return null;
              },
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: AppDimensions.spaceMD),
            FormFieldWidgets.buildTextField(
              controller: _nameController,
              label: 'Full Name',
              icon: Icons.person_outline,
              validator: (v) {
                if (v?.isEmpty ?? true) return 'Name is required';
                if (v!.trim().isEmpty) return 'Name cannot be empty';
                return null;
              },
              hint: 'Enter full name',
            ),
            const SizedBox(height: AppDimensions.spaceMD),
            FormFieldWidgets.buildDisabledTextField(
              controller: _emailController,
              label: 'Email Address',
              icon: Icons.email_outlined,
              hint: 'Auto-generated from name',
            ),
            const SizedBox(height: AppDimensions.spaceMD),
            FormFieldWidgets.buildDepartmentDropdown(
              controller: _depCodeController,
              onChanged: (value) {
                setState(() {
                  _depCodeController.text = value ?? '';
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final isEdit = widget.faculty != null;
      final faculty = Faculty(
        facultysnn: _ssnController.text,
        fullName: _nameController.text,
        email: _emailController.text,
        depCode:
            _depCodeController.text.isEmpty ? null : _depCodeController.text,
      );

      if (widget.faculty != null) {
        context
            .read<FacultyCubit>()
            .updateFaculty(_ssnController.text, faculty);
      } else {
        context.read<FacultyCubit>().createFaculty(faculty);
      }

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEdit
                ? '${faculty.fullName} updated successfully'
                : '${faculty.fullName} added successfully',
          ),
          backgroundColor: AppColors.accentGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusSM),
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.removeListener(_generateEmail);
    _ssnController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _depCodeController.dispose();
    _animationController.dispose();
    super.dispose();
  }
}
