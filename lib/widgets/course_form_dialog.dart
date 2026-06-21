import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/courses_cubit.dart';
import '../models/models.dart';
import '../core/app_colors.dart';
import '../core/app_dimensions.dart';
import '../core/app_text_styles.dart';

class CourseFormDialog extends StatefulWidget {
  final Course? course;

  const CourseFormDialog({super.key, this.course});

  @override
  State<CourseFormDialog> createState() => _CourseFormDialogState();
}

class _CourseFormDialogState extends State<CourseFormDialog>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _codeController;
  late TextEditingController _nameController;
  late TextEditingController _creditsController;
  late TextEditingController _depCodeController;
  late String _hasLab;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _codeController =
        TextEditingController(text: widget.course?.courseCode ?? '');
    _nameController =
        TextEditingController(text: widget.course?.courseName ?? '');
    _creditsController = TextEditingController(
        text: widget.course?.creditHours.toString() ?? '3');
    _depCodeController =
        TextEditingController(text: widget.course?.depCode ?? '');
    _hasLab = widget.course?.hasLab ?? 'NO';

    // Add listener to auto-set department based on course code
    _codeController.addListener(_onCourseCodeChanged);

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

  void _onCourseCodeChanged() {
    final code = _codeController.text.toUpperCase();
    if (code.length >= 2) {
      // Extract department prefix (first 2 letters)
      final prefix = code.substring(0, 2);
      // Valid departments: CS, IS, AI, BS
      if (prefix == 'CS' ||
          prefix == 'IS' ||
          prefix == 'AI' ||
          prefix == 'BS') {
        setState(() {
          _depCodeController.text = prefix;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.course != null;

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
                _buildHeader(isEdit),
                _buildForm(),
                _buildActions(isEdit),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isEdit) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingLG),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: AppColors.studentGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppDimensions.radiusLG + 8),
          topRight: Radius.circular(AppDimensions.radiusLG + 8),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppDimensions.paddingMD),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
            ),
            child: Icon(
              Icons.menu_book_rounded,
              color: Colors.white,
              size: AppDimensions.iconLG,
            ),
          ),
          const SizedBox(width: AppDimensions.spaceMD),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEdit ? 'Edit Course' : 'Add New Course',
                  style: AppTextStyles.titleLarge.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceXS / 2),
                Text(
                  isEdit ? 'Update course information' : 'Create a new course',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close_rounded, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    final isEdit = widget.course != null;

    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingLG),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTextField(
              controller: _codeController,
              label: 'Course Code',
              icon: Icons.tag_outlined,
              enabled: !isEdit,
              validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
              hint: 'e.g., CS101',
            ),
            const SizedBox(height: AppDimensions.spaceMD),
            _buildTextField(
              controller: _nameController,
              label: 'Course Name',
              icon: Icons.book_outlined,
              validator: (v) {
                if (v?.isEmpty ?? true) return 'Required';
                if (v!.trim().isEmpty) return 'Course name cannot be empty';
                return null;
              },
              hint: 'Enter course name',
            ),
            const SizedBox(height: AppDimensions.spaceMD),
            Row(
              children: [
                Expanded(
                  child: _buildCreditHoursDropdown(),
                ),
                const SizedBox(width: AppDimensions.spaceMD),
                Expanded(
                  child: _buildTextField(
                    controller: _depCodeController,
                    label: 'Department',
                    icon: Icons.business_outlined,
                    hint: 'Auto-filled from code',
                    enabled: false,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spaceMD),
            _buildDropdown(),
          ],
        ),
      ),
    );
  }

  Widget _buildCreditHoursDropdown() {
    final creditHours = ['3', '6'];
    final currentValue = creditHours.contains(_creditsController.text)
        ? _creditsController.text
        : '3';

    return DropdownButtonFormField<String>(
      value: currentValue,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Credit Hours',
        prefixIcon: Icon(Icons.access_time_outlined,
            color: AppColors.studentGradient[0]),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          borderSide: BorderSide(color: AppColors.studentGradient[0], width: 2),
        ),
      ),
      items: creditHours.map((String hours) {
        return DropdownMenuItem<String>(
          value: hours,
          child: Text(
            '$hours Hours',
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      selectedItemBuilder: (BuildContext context) {
        return creditHours.map((String hours) {
          return Text(
            '$hours Hours',
            overflow: TextOverflow.ellipsis,
          );
        }).toList();
      },
      onChanged: (value) {
        setState(() {
          _creditsController.text = value!;
        });
      },
      validator: (value) =>
          value == null || value.isEmpty ? 'Please select credit hours' : null,
      hint: const Text('Select Credit Hours'),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    bool enabled = true,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      validator: validator,
      style: AppTextStyles.bodyMedium,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.studentGradient[0]),
        filled: true,
        fillColor: enabled ? Colors.white : AppColors.backgroundLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          borderSide: BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          borderSide: BorderSide(color: AppColors.studentGradient[0], width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          borderSide: BorderSide(color: AppColors.accentRed),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          borderSide: BorderSide(color: AppColors.border.withOpacity(0.5)),
        ),
      ),
    );
  }

  Widget _buildDropdown() {
    return DropdownButtonFormField<String>(
      value: _hasLab,
      decoration: InputDecoration(
        labelText: 'Has Lab',
        prefixIcon:
            Icon(Icons.science_outlined, color: AppColors.studentGradient[0]),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          borderSide: BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          borderSide: BorderSide(color: AppColors.studentGradient[0], width: 2),
        ),
      ),
      items: const [
        DropdownMenuItem(value: 'YES', child: Text('YES')),
        DropdownMenuItem(value: 'NO', child: Text('NO')),
      ],
      onChanged: (v) => setState(() => _hasLab = v ?? 'NO'),
    );
  }

  Widget _buildActions(bool isEdit) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingLG),
      decoration: BoxDecoration(
        color: AppColors.backgroundLight,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(AppDimensions.radiusLG + 8),
          bottomRight: Radius.circular(AppDimensions.radiusLG + 8),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingLG,
                vertical: AppDimensions.paddingMD,
              ),
            ),
            child: const Text('Cancel'),
          ),
          const SizedBox(width: AppDimensions.spaceSM),
          ElevatedButton.icon(
            onPressed: _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.studentGradient[0],
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingLG,
                vertical: AppDimensions.paddingMD,
              ),
              elevation: AppDimensions.elevationSM,
            ),
            icon: Icon(isEdit ? Icons.check_rounded : Icons.add_rounded),
            label: Text(isEdit ? 'Update' : 'Create'),
          ),
        ],
      ),
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final isEdit = widget.course != null;
      final course = Course(
        courseCode: _codeController.text,
        courseName: _nameController.text,
        creditHours: int.parse(_creditsController.text),
        hasLab: _hasLab,
        depCode:
            _depCodeController.text.isEmpty ? null : _depCodeController.text,
      );

      if (widget.course != null) {
        context.read<CoursesCubit>().updateCourse(_codeController.text, course);
      } else {
        context.read<CoursesCubit>().createCourse(course);
      }

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEdit
                ? '${course.courseName} updated successfully'
                : '${course.courseName} added successfully',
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
    _codeController.removeListener(_onCourseCodeChanged);
    _codeController.dispose();
    _nameController.dispose();
    _creditsController.dispose();
    _depCodeController.dispose();
    _animationController.dispose();
    super.dispose();
  }
}
