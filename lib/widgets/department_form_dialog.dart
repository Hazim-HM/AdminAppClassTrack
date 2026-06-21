import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/departments_cubit.dart';
import '../models/models.dart';
import '../core/app_colors.dart';
import '../core/app_dimensions.dart';
import '../core/app_text_styles.dart';
import '../core/constants.dart';

class DepartmentFormDialog extends StatefulWidget {
  final Department? department;

  const DepartmentFormDialog({super.key, this.department});

  @override
  State<DepartmentFormDialog> createState() => _DepartmentFormDialogState();
}

class _DepartmentFormDialogState extends State<DepartmentFormDialog>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _codeController;
  late TextEditingController _titleController;
  late TextEditingController _headController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  List<Faculty> _facultyList = [];
  bool _isLoadingFaculty = false;

  @override
  void initState() {
    super.initState();
    _codeController =
        TextEditingController(text: widget.department?.depCode ?? '');
    _titleController =
        TextEditingController(text: widget.department?.title ?? '');
    _headController =
        TextEditingController(text: widget.department?.headOfDepartment ?? '');

    // Load faculty members for dropdown
    _loadFaculty();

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

  Future<void> _loadFaculty() async {
    setState(() => _isLoadingFaculty = true);
    try {
      final response =
          await supabase.from('faculty').select().order('fullname');
      setState(() {
        _facultyList =
            (response as List).map((json) => Faculty.fromJson(json)).toList();
        _isLoadingFaculty = false;
      });
    } catch (e) {
      setState(() => _isLoadingFaculty = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading faculty: $e'),
            backgroundColor: AppColors.accentRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.department != null;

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
              Icons.business_rounded,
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
                  isEdit ? 'Edit Department' : 'Add New Department',
                  style: AppTextStyles.titleLarge.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceXS / 2),
                Text(
                  isEdit
                      ? 'Update department information'
                      : 'Create a new department',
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
    final isEdit = widget.department != null;

    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingLG),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDepartmentCodeDropdown(isEdit),
            const SizedBox(height: AppDimensions.spaceMD),
            _buildTextField(
              controller: _titleController,
              label: 'Department Title',
              icon: Icons.title_outlined,
              validator: (v) {
                if (v?.isEmpty ?? true) return 'Required';
                if (v!.trim().isEmpty) return 'Title cannot be empty';
                return null;
              },
              hint: 'Enter department title',
            ),
            const SizedBox(height: AppDimensions.spaceMD),
            _buildHeadOfDepartmentDropdown(),
          ],
        ),
      ),
    );
  }

  Widget _buildDepartmentCodeDropdown(bool isEdit) {
    final departments = [
      {'code': 'CS', 'name': 'Computer Science'},
      {'code': 'IS', 'name': 'Information Systems'},
      {'code': 'AI', 'name': 'Artificial Intelligence'},
      {'code': 'BS', 'name': 'Basic Sciences'},
    ];

    final currentValue = _codeController.text.isEmpty ||
            !departments.any((d) => d['code'] == _codeController.text)
        ? null
        : _codeController.text;

    return DropdownButtonFormField<String>(
      value: currentValue,
      decoration: InputDecoration(
        labelText: 'Department Code',
        prefixIcon:
            Icon(Icons.tag_outlined, color: AppColors.studentGradient[0]),
        filled: true,
        fillColor: isEdit ? AppColors.backgroundLight : Colors.white,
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
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          borderSide: BorderSide(color: AppColors.border.withOpacity(0.5)),
        ),
      ),
      items: departments.map((dept) {
        return DropdownMenuItem<String>(
          value: dept['code'],
          child: Text('${dept['code']} - ${dept['name']}'),
        );
      }).toList(),
      onChanged: isEdit
          ? null
          : (value) {
              setState(() {
                _codeController.text = value ?? '';
              });
            },
      validator: (value) =>
          value == null || value.isEmpty ? 'Please select a department' : null,
      hint: const Text('Select Department'),
    );
  }

  Widget _buildHeadOfDepartmentDropdown() {
    // Filter to show only Professors (those with rank or title indicating Professor)
    final professorsList = _facultyList.where((faculty) {
      // Check if the full name contains 'Prof' indicating they are a Professor
      return faculty.fullName.toLowerCase().contains('prof');
    }).toList();

    // Only show value if it exists in professor list
    final currentValue = _headController.text.isEmpty ||
            !professorsList.any((f) => f.facultysnn == _headController.text)
        ? null
        : _headController.text;

    return DropdownButtonFormField<String>(
      value: currentValue,
      decoration: InputDecoration(
        labelText: 'Head of Department',
        prefixIcon:
            Icon(Icons.person_outline, color: AppColors.studentGradient[0]),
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
      items: [
        const DropdownMenuItem<String>(
          value: '',
          child: Text('-- None --'),
        ),
        ...professorsList.map((faculty) {
          return DropdownMenuItem<String>(
            value: faculty.facultysnn,
            child: Text(faculty.fullName),
          );
        }).toList(),
      ],
      onChanged: _isLoadingFaculty
          ? null
          : (value) {
              setState(() {
                _headController.text = value ?? '';
              });
            },
      hint: _isLoadingFaculty
          ? const Text('Loading professors...')
          : const Text('Select Head of Department (Optional)'),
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
      final isEdit = widget.department != null;
      final department = Department(
        depCode: _codeController.text,
        title: _titleController.text,
        headOfDepartment:
            _headController.text.isEmpty ? null : _headController.text,
      );

      if (widget.department != null) {
        context
            .read<DepartmentsCubit>()
            .updateDepartment(_codeController.text, department);
      } else {
        context.read<DepartmentsCubit>().createDepartment(department);
      }

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEdit
                ? '${department.title} updated successfully'
                : '${department.title} added successfully',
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
    _codeController.dispose();
    _titleController.dispose();
    _headController.dispose();
    _animationController.dispose();
    super.dispose();
  }
}
