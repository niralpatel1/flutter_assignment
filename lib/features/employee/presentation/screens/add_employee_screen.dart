import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../providers/employee_provider.dart';

class AddEmployeeScreen extends ConsumerStatefulWidget {
  const AddEmployeeScreen({super.key});

  @override
  ConsumerState<AddEmployeeScreen> createState() => _AddEmployeeScreenState();
}

class _AddEmployeeScreenState extends ConsumerState<AddEmployeeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _jobController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _jobController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);
    final success = await ref.read(employeeProvider.notifier).addEmployee(
      _nameController.text.trim(),
      _jobController.text.trim(),
    );
    setState(() => _isSubmitting = false);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Employee added successfully!'),
            backgroundColor: Colors.green),
      );
      context.pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                ref.read(employeeProvider).error ?? 'Failed to add'),
            backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Employee'),
        leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.person_add,
                      size: 48,
                      color: Theme.of(context).colorScheme.primary),
                ),
              ),
              const SizedBox(height: 32),
              CustomTextField(
                label: 'Full Name *',
                hint: 'e.g. Minesh Patel',
                controller: _nameController,
                prefixIcon: const Icon(Icons.person_outline),
                validator: (v) => Validators.validateRequired(v, 'Name'),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Job / Department *',
                hint: 'e.g. Developer',
                controller: _jobController,
                prefixIcon: const Icon(Icons.work_outline),
                validator: (v) =>
                    Validators.validateRequired(v, 'Job/Department'),
              ),
              const SizedBox(height: 32),
              CustomButton(
                  label: 'Add Employee',
                  onPressed: _submit,
                  isLoading: _isSubmitting),
            ],
          ),
        ),
      ),
    );
  }
}