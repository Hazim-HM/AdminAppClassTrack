import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../core/app_colors.dart';
import '../core/app_dimensions.dart';
import '../core/app_text_styles.dart';
import '../core/constants.dart';
import '../cubit/semester_workflow_cubit.dart';
import '../models/models.dart';
import '../repositories/course_offering_repository.dart';

class SemesterWorkflowScreen extends StatefulWidget {
  const SemesterWorkflowScreen({super.key});

  @override
  State<SemesterWorkflowScreen> createState() => _SemesterWorkflowScreenState();
}

class _SemesterWorkflowScreenState extends State<SemesterWorkflowScreen> {
  int _currentStep = 0;

  // Step 1 Controllers
  int _selectedLevel = 1;
  String _selectedMajor = 'ALL';
  String _selectedSemester = 'FALL';
  late TextEditingController _academicYearController;
  late List<String> _academicYears;

  // Step 3 Controllers
  DateTime _startDate = DateTime.now();

  // Resource Data
  List<Faculty> _facultyList = [];
  List<TA> _taList = [];
  List<Map<String, dynamic>> _roomList = [];
  List<Map<String, dynamic>> _slotList = [];
  bool _isLoadingResources = true;

  @override
  void initState() {
    super.initState();
    // Pre-fill academic year as current year / next year
    final now = DateTime.now();
    final currentYear = now.year;
    _academicYearController = TextEditingController(
      text: '$currentYear/${currentYear + 1}',
    );
    _loadResources();
  }

  Future<void> _loadResources() async {
    try {
      final facultyRes = await supabase.from('faculty').select();
      _facultyList = (facultyRes as List).map((e) => Faculty.fromJson(e)).toList();

      final taRes = await supabase.from('ta').select();
      _taList = (taRes as List).map((e) => TA.fromJson(e)).toList();

      final roomRes = await supabase.from('room').select('*');
      if ((roomRes as List).isNotEmpty) {
         print('\n=== ROOM COLUMNS: ${roomRes.first.keys} ===\n');
      }
      _roomList = List<Map<String, dynamic>>.from(roomRes);

      // Slot table confirmed as 'timeslot'
      final slotRes = await supabase.from('timeslot').select('*');
      _slotList = List<Map<String, dynamic>>.from(slotRes as List);
      
      setState(() {
        _isLoadingResources = false;
      });
    } catch (e) {
      print('Error loading resources: $e');
      setState(() {
        _isLoadingResources = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SemesterWorkflowCubit(),
      child: Scaffold(
        backgroundColor: AppColors.backgroundLight,
        appBar: AppBar(
          backgroundColor: const Color(0xFF6366F1),
          title: Text(
            'Initialize Semester',
            style: AppTextStyles.titleLarge.copyWith(color: Colors.white),
          ),
          leading: const BackButton(color: Colors.white),
        ),
        body: BlocConsumer<SemesterWorkflowCubit, SemesterWorkflowState>(
          listener: (context, state) {
            if (state is SemesterWorkflowError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error: ${state.message}'), backgroundColor: Colors.red),
              );
            } else if (state is SemesterWorkflowStep2Ready) {
              setState(() => _currentStep = 1);
            } else if (state is SemesterWorkflowCompleted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Workflow Completed Successfully!'), backgroundColor: Colors.green),
              );
              Navigator.pop(context);
            }
          },
          builder: (context, state) {
            if (_isLoadingResources) {
              return const Center(child: CircularProgressIndicator());
            }

            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.light(primary: Color(0xFF6366F1)),
              ),
              child: Stepper(
                type: StepperType.horizontal,
                currentStep: _currentStep,
                controlsBuilder: (context, details) => const SizedBox.shrink(),
                steps: [
                  Step(
                    title: const Text('Open Courses'),
                    isActive: _currentStep >= 0,
                    state: _currentStep > 0 ? StepState.complete : StepState.indexed,
                    content: _buildStep1(context, state),
                  ),
                  Step(
                    title: const Text('Assign Resources'),
                    isActive: _currentStep >= 1,
                    state: _currentStep > 1 ? StepState.complete : StepState.indexed,
                    content: _buildStep2(context, state),
                  ),
                  Step(
                    title: const Text('Instances'),
                    isActive: _currentStep >= 2,
                    content: _buildStep3(context, state),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStep1(BuildContext context, SemesterWorkflowState state) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Select Level & Details', style: AppTextStyles.titleMedium),
            const SizedBox(height: AppDimensions.spaceMD),
            DropdownButtonFormField<int>(
              value: _selectedLevel,
              decoration: const InputDecoration(labelText: 'Academic Level', border: OutlineInputBorder()),
              items: [1, 2, 3, 4,  5, 6]
                  .map((e) => DropdownMenuItem(value: e, child: Text('Level $e')))
                  .toList(),
              onChanged: (val) => setState(() => _selectedLevel = val ?? 1),
            ),
            const SizedBox(height: AppDimensions.spaceMD),
            DropdownButtonFormField<String>(
              value: _selectedMajor,
              decoration: const InputDecoration(labelText: 'Major', border: OutlineInputBorder()),
              items: ['ALL', 'CS', 'IS']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) => setState(() => _selectedMajor = val ?? 'ALL'),
            ),
            const SizedBox(height: AppDimensions.spaceMD),
            TextField(
              controller: _academicYearController,
              decoration: const InputDecoration(
                labelText: 'Academic Year',
                border: OutlineInputBorder(),
                hintText: 'e.g. 2026/2027',
              ),
            ),
            const SizedBox(height: AppDimensions.spaceMD),
            DropdownButtonFormField<String>(
              value: _selectedSemester,
              decoration: const InputDecoration(labelText: 'Semester', border: OutlineInputBorder()),
              items: ['FALL', 'SPRING']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) => setState(() => _selectedSemester = val ?? 'FALL'),
            ),
            const SizedBox(height: AppDimensions.spaceLG),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: state is SemesterWorkflowLoading
                    ? null
                    : () {
                        context.read<SemesterWorkflowCubit>().openCourses(
                              level: _selectedLevel,
                              major: _selectedMajor,
                              academicYear: _academicYearController.text.trim(),
                              semester: _selectedSemester,
                            );
                      },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1)),
                child: state is SemesterWorkflowLoading && state.currentStep == 1
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Open Courses', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep2(BuildContext context, SemesterWorkflowState state) {
    if (state is! SemesterWorkflowStep2Ready && state is! SemesterWorkflowLoading) {
      return const SizedBox(height: 200, child: Center(child: Text('Complete Step 1 First')));
    }

    if (state is SemesterWorkflowLoading && state.currentStep == 2) {
      return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
    }

    if (state is SemesterWorkflowStep2Ready) {
      final lectures = state.emptyLectures;
      final sections = state.emptySections;

      if (lectures.isEmpty && sections.isEmpty) {
        return Column(
          children: [
            const Icon(Icons.check_circle, size: 64, color: Colors.green),
            const SizedBox(height: 16),
            const Text('All offerings are assigned!'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => setState(() => _currentStep = 2),
              child: const Text('Proceed to Step 3'),
            ),
          ],
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (lectures.isNotEmpty) ...[
            Text('Lecture Offerings (${lectures.length} Pending)', style: AppTextStyles.titleMedium),
            const SizedBox(height: 8),
            ...lectures.map((e) => _buildLectureAssignmentCard(context, e)),
            const SizedBox(height: 16),
          ],
          if (sections.isNotEmpty) ...[
            Text('Section Offerings (${sections.length} Pending)', style: AppTextStyles.titleMedium),
            const SizedBox(height: 8),
            ...sections.map((e) => _buildSectionAssignmentCard(context, e)),
            const SizedBox(height: 16),
          ],
          ElevatedButton(
            onPressed: () {
              context.read<SemesterWorkflowCubit>().saveAssignments();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6366F1), 
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Save Assignments & Refresh'),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              // Proceed even if not fully assigned, based on user discretion
              setState(() => _currentStep = 2);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981), 
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Continue to Step 3'),
          )
        ],
      );
    }

    return const SizedBox();
  }

  Widget _buildLectureAssignmentCard(BuildContext context, LectureOffering offering) {
    // Filter to only lecture-type rooms
    final lectureRooms = _roomList
        .where((r) => (r['roomtype'] as String?)?.toUpperCase() == 'LECTURE')
        .toList();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Course: ${offering.courseCode}', style: AppTextStyles.titleSmall),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Assign Doctor', isDense: true),
              value: offering.facultySnn,
              items: _facultyList.map((e) => DropdownMenuItem(value: e.facultysnn, child: Text(e.fullName))).toList(),
              onChanged: (val) {
                if (val != null) {
                  context.read<SemesterWorkflowCubit>().updateLectureLocal(offering.lectureOfferingId, doctorSnn: val);
                }
              },
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Room (Lecture)', isDense: true),
                    value: offering.roomId,
                    items: lectureRooms.map((e) => DropdownMenuItem(
                      value: e['roomid'].toString(),
                      child: Text('${e['roomid']} — ${e['capacity']} seats'),
                    )).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        context.read<SemesterWorkflowCubit>().updateLectureLocal(offering.lectureOfferingId, roomId: val);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Time Slot', isDense: true),
                    value: offering.slotId,
                    items: _slotList.map((e) => DropdownMenuItem(
                      value: e['slotid'].toString(),
                      child: Text('${e['dayofweek']} ${e['starttime']}'),
                    )).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        context.read<SemesterWorkflowCubit>().updateLectureLocal(offering.lectureOfferingId, slotId: val);
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionAssignmentCard(BuildContext context, SectionOffering offering) {
    // Filter to only section/lab-type rooms
    final sectionRooms = _roomList
        .where((r) => (r['roomtype'] as String?)?.toUpperCase() == 'SECTION')
        .toList();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Course: ${offering.courseCode} (Group ${offering.groupNumber ?? "N/A"})', style: AppTextStyles.titleSmall),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Assign TA', isDense: true),
              value: offering.facultySnn,
              items: _taList.map((e) => DropdownMenuItem(value: e.tasnn, child: Text(e.fullName))).toList(),
              onChanged: (val) {
                if (val != null) {
                  context.read<SemesterWorkflowCubit>().updateSectionLocal(offering.sectionOfferingId, taSnn: val);
                }
              },
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Room (Section)', isDense: true),
                    value: offering.roomId,
                    items: sectionRooms.map((e) => DropdownMenuItem(
                      value: e['roomid'].toString(),
                      child: Text('${e['roomid']} — ${e['capacity']} seats'),
                    )).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        context.read<SemesterWorkflowCubit>().updateSectionLocal(offering.sectionOfferingId, roomId: val);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Time Slot', isDense: true),
                    value: offering.slotId,
                    items: _slotList.map((e) => DropdownMenuItem(
                      value: e['slotid'].toString(),
                      child: Text('${e['dayofweek']} ${e['starttime']}'),
                    )).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        context.read<SemesterWorkflowCubit>().updateSectionLocal(offering.sectionOfferingId, slotId: val);
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep3(BuildContext context, SemesterWorkflowState state) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Generate Class Instances', style: AppTextStyles.titleMedium),
            const SizedBox(height: AppDimensions.spaceMD),
            const Text('Select the official semester start date to generate the schedule instances.'),
            const SizedBox(height: AppDimensions.spaceLG),
            InkWell(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _startDate,
                  firstDate: DateTime.now().subtract(const Duration(days: 365)),
                  lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
                );
                if (date != null) {
                  setState(() => _startDate = date);
                }
              },
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Semester Start Date',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                child: Text(DateFormat('yyyy-MM-dd').format(_startDate)),
              ),
            ),
            const SizedBox(height: AppDimensions.spaceXL),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: state is SemesterWorkflowLoading
                    ? null
                    : () {
                        context.read<SemesterWorkflowCubit>().generateInstances(
                              academicYear: _academicYearController.text.trim(),
                              semester: _selectedSemester,
                              startDate: DateFormat('yyyy-MM-dd').format(_startDate),
                            );
                      },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1), foregroundColor: Colors.white),
                child: state is SemesterWorkflowLoading && state.currentStep == 3
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Generate Instances'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
