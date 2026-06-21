import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/students_cubit.dart';
import '../models/models.dart';
import '../utils/email_generator.dart';
import '../core/app_colors.dart';
import '../core/app_dimensions.dart';
import '../core/constants.dart';
import 'common_form_fields.dart';
import 'form_dialog_header.dart';
import 'form_dialog_actions.dart';

class StudentFormDialog extends StatefulWidget {
  final Student? student;
  final String? studentType; // 'NewComer' or 'Transferred'

  const StudentFormDialog({
    super.key,
    this.student,
    this.studentType,
  });

  @override
  State<StudentFormDialog> createState() => _StudentFormDialogState();
}

class _StudentFormDialogState extends State<StudentFormDialog>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  TextEditingController? _idController;
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _entryController;
  late TextEditingController _majorController;
  late TextEditingController _levelController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  bool _isLoadingId = false;

  @override
  void initState() {
    super.initState();

    // Check if this is a new student or editing existing
    final isNewStudent = widget.student == null;

    _idController =
        TextEditingController(text: widget.student?.studentid ?? '');
    _nameController =
        TextEditingController(text: widget.student?.fullName ?? '');
    _emailController = TextEditingController(text: widget.student?.email ?? '');

    // Set smart defaults based on student type
    if (isNewStudent) {
      // Set defaults based on student type
      if (widget.studentType == 'NewComer') {
        // NewComer defaults
        _majorController = TextEditingController(text: 'ALL');
        _entryController =
            TextEditingController(text: DateTime.now().year.toString());
        _levelController = TextEditingController(text: '1');
      } else {
        // Transferred student - leave fields empty for manual entry
        _majorController = TextEditingController(text: '');
        _entryController = TextEditingController(text: '');
        _levelController = TextEditingController(text: '');
      }
    } else {
      // Use existing values when editing
      _majorController =
          TextEditingController(text: widget.student?.major ?? '');
      _entryController =
          TextEditingController(text: widget.student?.entryyYear ?? '');
      _levelController = TextEditingController(
          text: widget.student?.academiclevel?.toString() ?? '');
    }

    // Auto-generate ID and email for new students
    if (isNewStudent) {
      _generateNextStudentId();
    }

    // Auto-generate email when name or ID changes
    _nameController.addListener(_generateEmail);
    _idController!.addListener(_generateEmail);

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

  Future<void> _generateNextStudentId() async {
    setState(() => _isLoadingId = true);
    try {
      // Fetch all student IDs to find the maximum sequence number
      final response = await supabase.from('student').select('studentid');

      if (response.isNotEmpty) {
        // Find the maximum sequence number from IDs like CMP-100004-F2022
        int maxSeq = 100000;

        for (var student in response) {
          final id = student['studentid'] as String?;
          if (id != null && id.startsWith('CMP-')) {
            // Extract sequence number from CMP-XXXXXX-FYYYY
            final parts = id.split('-');
            if (parts.length >= 2) {
              final seqNum = int.tryParse(parts[1]);
              if (seqNum != null && seqNum > maxSeq) {
                maxSeq = seqNum;
              }
            }
          }
        }

        // Generate next ID: CMP-XXXXXX-FYYYY
        final nextSeq = maxSeq + 1;
        final year = DateTime.now().year;
        _idController!.text =
            'CMP-${nextSeq.toString().padLeft(6, '0')}-F$year';
      } else {
        // If no students exist, start with CMP-100001-FYYYY
        final year = DateTime.now().year;
        _idController!.text = 'CMP-100001-F$year';
      }
    } catch (e) {
      // If error, use a default ID
      final year = DateTime.now().year;
      _idController!.text = 'CMP-100001-F$year';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not auto-generate ID: ${e.toString()}'),
            backgroundColor: AppColors.accentRed,
          ),
        );
      }
    } finally {
      setState(() => _isLoadingId = false);
    }
  }

  void _generateEmail() {
    // Auto-generate email for both new and existing students when name or ID changes
    if (_nameController.text.isNotEmpty && _idController!.text.isNotEmpty) {
      _emailController.text = EmailGenerator.generateStudentEmail(
        _nameController.text,
        _idController!.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.student != null;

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
                  title: isEdit ? 'Edit Student' : 'Add New Student',
                  subtitle: isEdit
                      ? 'Update student information'
                      : 'ID & Email auto-generated',
                  icon: Icons.school_rounded,
                  onClose: () => Navigator.pop(context),
                ),
                _buildForm(),
                FormDialogActions(
                  onCancel: () => Navigator.pop(context),
                  onSubmit: _submit,
                  submitText: isEdit ? 'Update' : 'Create',
                  isEdit: isEdit,
                  isLoading: _isLoadingId,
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
            FormFieldWidgets.buildDisabledTextField(
              controller: _idController!,
              label: 'Student ID',
              icon: Icons.badge_outlined,
              hint: _isLoadingId ? 'Generating...' : 'Auto-generated',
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
              hint: 'Auto-generated from name & ID',
            ),
            const SizedBox(height: AppDimensions.spaceMD),
            Row(
              children: [
                Expanded(
                  child: FormFieldWidgets.buildTextField(
                    controller: _entryController,
                    label: 'Entry Year',
                    icon: Icons.calendar_today_outlined,
                    keyboardType: TextInputType.number,
                    hint: 'e.g., 2022',
                  ),
                ),
                const SizedBox(width: AppDimensions.spaceMD),
                Expanded(
                  child: FormFieldWidgets.buildMajorDropdown(
                    controller: _majorController,
                    onChanged: (value) {
                      setState(() {
                        _majorController.text = value ?? '';
                      });
                    },
                    required: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spaceMD),
            FormFieldWidgets.buildTextField(
              controller: _levelController,
              label: 'Academic Level',
              icon: Icons.stairs_outlined,
              keyboardType: TextInputType.number,
              hint: '1, 2, 3, or 4',
              validator: (v) {
                if (v?.isEmpty ?? true) return null;
                final level = int.tryParse(v!);
                if (level == null || level < 1 || level > 4) {
                  return 'Level must be 1-4';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final isEdit = widget.student != null;
      final student = Student(
        studentid: _idController!.text,
        fullName: _nameController.text,
        email: _emailController.text,
        entryyYear: _entryController.text,
        major: _majorController.text.isEmpty ? null : _majorController.text,
        academiclevel: _levelController.text.isEmpty
            ? null
            : int.tryParse(_levelController.text),
      );

      if (widget.student != null) {
        context
            .read<StudentsCubit>()
            .updateStudent(_idController!.text, student);
      } else {
        context.read<StudentsCubit>().createStudent(student);
      }

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEdit
                ? '${student.fullName} updated successfully'
                : '${student.fullName} added successfully',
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
    _idController!.removeListener(_generateEmail);
    _idController!.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _entryController.dispose();
    _majorController.dispose();
    _levelController.dispose();
    _animationController.dispose();
    super.dispose();
  }
}
