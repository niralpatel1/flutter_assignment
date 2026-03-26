import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/base64_helper.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../data/models/student_model.dart';
import '../providers/student_provider.dart';
import '../widgets/file_picker_field.dart';
import '../widgets/subject_selector.dart';

class StudentFormScreen extends ConsumerStatefulWidget {
  const StudentFormScreen({super.key});

  @override
  ConsumerState<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends ConsumerState<StudentFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _dobController = TextEditingController();
  final _admissionController = TextEditingController();
  final _addressController = TextEditingController();

  // State
  DateTime? _dobDate;
  DateTime? _admissionDate;
  String? _certBase64;
  String? _certExt;
  String? _certFileName;
  String? _subjectError;
  String? _certError;

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _dobController.dispose();
    _admissionController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  // ── Date & Time Picker ─────────────────────────────────

  Future<void> _pickDateTime(bool isDob) async {
    final now = DateTime.now();
    final initialDate = isDob
        ? (_dobDate ?? DateTime(2000))
        : (_admissionDate ?? now);

    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (date == null) return;

    if (!mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: isDob
          ? TimeOfDay.fromDateTime(_dobDate ?? now)
          : TimeOfDay.fromDateTime(_admissionDate ?? now),
    );
    if (time == null) return;

    final combined = DateTime(
      date.year, date.month, date.day, time.hour, time.minute,
    );
    final formatted = DateFormatter.toDisplay(combined);

    setState(() {
      if (isDob) {
        _dobDate = combined;
        _dobController.text = formatted;
      } else {
        _admissionDate = combined;
        _admissionController.text = formatted;
      }
    });
  }

  // ── File Picker ────────────────────────────────────────

  Future<void> _pickCertificate() async {
    final result = await FilePickerField.pickFile();
    if (result == null) return;
    try {
      final processed = await Base64Helper.processFile(result.path);
      setState(() {
        _certBase64 = processed.base64;
        _certExt = processed.ext;
        _certFileName = result.name;
        _certError = null;
      });
    } catch (e) {
      setState(() => _certError = 'Failed to process file');
    }
  }

  // ── Submit ─────────────────────────────────────────────

  Future<void> _onSubmit() async {
    // Clear custom errors
    setState(() {
      _subjectError = null;
      _certError = null;
    });

    final formValid = _formKey.currentState!.validate();

    // Subject validation
    final selectedIds =
        ref.read(studentProvider).selectedSubjectIds;
    if (selectedIds.length < 4) {
      setState(() => _subjectError = 'Please select at least 4 subjects');
    }

    // Certificate validation
    if (_certBase64 == null || _certBase64!.isEmpty) {
      setState(() => _certError = 'Birth certificate is required');
    }

    // DOB vs Admission cross-validation
    if (_dobDate != null &&
        _admissionDate != null &&
        _dobDate!.isAfter(_admissionDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Date of birth cannot be after admission date'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!formValid ||
        selectedIds.length < 4 ||
        _certBase64 == null) {
      return;
    }

    FocusScope.of(context).unfocus();

    final student = StudentModel(
      studentName: _nameController.text.trim().toUpperCase(),
      studentAddress: _addressController.text.trim(),
      dob: DateFormatter.toApi(_dobDate!),
      dateOfAdmission: DateFormatter.toApi(_admissionDate!),
      mobileNo: _mobileController.text.trim(),
      dobCertificate: _certBase64!,
      attachmentExt: _certExt ?? '',
      subjects: selectedIds
          .map((id) => SubjectItem(subjectId: id))
          .toList(),
    );

    final success =
    await ref.read(studentProvider.notifier).saveStudent(student);

    if (!mounted) return;
    if (success) {
      _resetForm();
      _showSuccessDialog();
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _nameController.clear();
    _mobileController.clear();
    _dobController.clear();
    _admissionController.clear();
    _addressController.clear();
    setState(() {
      _dobDate = null;
      _admissionDate = null;
      _certBase64 = null;
      _certExt = null;
      _certFileName = null;
      _subjectError = null;
      _certError = null;
    });
    ref.read(studentProvider.notifier).clearSubjects();
    ref.read(studentProvider.notifier).resetStatus();
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 64),
            const SizedBox(height: 16),
            const Text(
              'Student Registered!',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Details saved successfully.',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 44),
            ),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final studentState = ref.watch(studentProvider);
    final isLoading =
        studentState.status == StudentFormStatus.loading;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        title: const Text('Student Registration'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SectionCard(
                title: 'Personal Information',
                icon: Icons.person_outline,
                children: [
                  // Student Name — auto uppercase, max 50
                  CustomTextField(
                    label: 'Student Name *',
                    hint: 'Enter full name',
                    controller: _nameController,
                    maxLength: 50,
                    validator: Validators.validateStudentName,
                    onChanged: (v) {
                      final upper = v.toUpperCase();
                      if (_nameController.text != upper) {
                        _nameController.value = TextEditingValue(
                          text: upper,
                          selection: TextSelection.collapsed(
                              offset: upper.length),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 14),

                  // Mobile — numbers only, max 10
                  CustomTextField(
                    label: 'Mobile No *',
                    hint: '10-digit mobile number',
                    controller: _mobileController,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    validator: Validators.validateMobile,
                  ),
                  const SizedBox(height: 14),

                  // Address
                  CustomTextField(
                    label: 'Student Address *',
                    hint: 'Enter full address',
                    controller: _addressController,
                    maxLines: 3,
                    validator: Validators.validateAddress,
                  ),
                ],
              ),
              const SizedBox(height: 12),

              _SectionCard(
                title: 'Date & Time',
                icon: Icons.calendar_today_outlined,
                children: [
                  // Date of Birth
                  CustomTextField(
                    label: 'Date of Birth *',
                    hint: 'dd-MMM-yyyy HH:mm',
                    controller: _dobController,
                    readOnly: true,
                    onTap: () => _pickDateTime(true),
                    suffixIcon: const Icon(Icons.calendar_month),
                    validator: (_) =>
                        Validators.validateDob(_dobDate, _admissionDate),
                  ),
                  const SizedBox(height: 14),

                  // Admission Date & Time
                  CustomTextField(
                    label: 'Date & Time of Admission *',
                    hint: 'dd-MMM-yyyy HH:mm',
                    controller: _admissionController,
                    readOnly: true,
                    onTap: () => _pickDateTime(false),
                    suffixIcon: const Icon(Icons.access_time),
                    validator: (_) =>
                        Validators.validateAdmissionDate(_admissionDate),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              _SectionCard(
                title: 'Documents',
                icon: Icons.attach_file,
                children: [
                  FilePickerField(
                    label: 'Birth Certificate Attachment *',
                    fileName: _certFileName,
                    errorText: _certError,
                    onPick: _pickCertificate,
                    onClear: () => setState(() {
                      _certBase64 = null;
                      _certExt = null;
                      _certFileName = null;
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              _SectionCard(
                title: 'Subjects',
                icon: Icons.book_outlined,
                children: [
                  SubjectSelector(
                    subjects: studentState.subjects,
                    selectedIds: studentState.selectedSubjectIds,
                    onToggle: (id) =>
                        ref.read(studentProvider.notifier).toggleSubject(id),
                    errorText: _subjectError,
                    isLoading: studentState.subjectsLoading,
                  ),
                  if (!studentState.subjectsLoading &&
                      studentState.subjects.isEmpty &&
                      (studentState.error != null &&
                          studentState.error!.isNotEmpty))
                    Padding(
                      padding: const EdgeInsets.only(top: 8, left: 4, right: 4),
                      child: Text(
                        studentState.error!,
                        style: TextStyle(color: Colors.red.shade700, fontSize: 12),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),

              // API Error
              if (studentState.status == StudentFormStatus.error &&
                  studentState.error != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline,
                          color: Colors.red.shade600, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          studentState.error!,
                          style:
                          TextStyle(color: Colors.red.shade700, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),

              CustomButton(
                label: 'Save Student Details',
                onPressed: _onSubmit,
                isLoading: isLoading,
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Section Card Helper Widget ─────────────────────────────

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon,
                    size: 18,
                    color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }
}
