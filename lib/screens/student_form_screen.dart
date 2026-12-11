import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/student_model.dart';
import '../providers/student_provider.dart';
import '../theme/app_theme.dart';

class StudentFormScreen extends StatefulWidget {
  final Student? existingStudent;

  const StudentFormScreen({super.key, this.existingStudent});

  @override
  State<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends State<StudentFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _rollController;
  late final TextEditingController _regController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _sessionController;
  late final TextEditingController _cgpaController;
  late final TextEditingController _addressController;

  String _selectedDepartment = 'Computer Science';
  String _selectedGender = 'Male';
  int _selectedSemester = 1;
  bool _isSaving = false;

  final List<String> _departmentOptions = [
    'Computer Science',
    'Software Engineering',
    'Data Science',
    'Electrical Engineering',
    'Mechanical Engineering',
    'Business Administration',
    'Mathematics',
  ];

  final List<String> _genderOptions = ['Male', 'Female', 'Other'];

  bool get isEditing => widget.existingStudent != null;

  @override
  void initState() {
    super.initState();
    final s = widget.existingStudent;
    _nameController = TextEditingController(text: s?.name ?? '');
    _rollController = TextEditingController(text: s?.rollNumber ?? '');
    _regController = TextEditingController(text: s?.registrationNumber ?? '');
    _emailController = TextEditingController(text: s?.email ?? '');
    _phoneController = TextEditingController(text: s?.phone ?? '');
    _sessionController = TextEditingController(text: s?.sessionYear ?? '2024-2028');
    _cgpaController = TextEditingController(
        text: (s != null && s.cgpa > 0) ? s.cgpa.toStringAsFixed(2) : '');
    _addressController = TextEditingController(text: s?.address ?? '');

    if (s != null) {
      if (!_departmentOptions.contains(s.department)) {
        _departmentOptions.add(s.department);
      }
      _selectedDepartment = s.department;
      if (s.gender.isNotEmpty && _genderOptions.contains(s.gender)) {
        _selectedGender = s.gender;
      }
      _selectedSemester = s.semester.clamp(1, 12);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _rollController.dispose();
    _regController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _sessionController.dispose();
    _cgpaController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final provider = context.read<StudentProvider>();
    final cgpaValue = double.tryParse(_cgpaController.text.trim()) ?? 0.0;

    String? error;
    if (isEditing) {
      final updated = widget.existingStudent!.copyWith(
        name: _nameController.text.trim(),
        rollNumber: _rollController.text.trim(),
        registrationNumber: _regController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        department: _selectedDepartment,
        semester: _selectedSemester,
        sessionYear: _sessionController.text.trim(),
        gender: _selectedGender,
        cgpa: cgpaValue,
        address: _addressController.text.trim(),
      );
      error = await provider.updateStudent(updated);
    } else {
      error = await provider.addStudent(
        name: _nameController.text.trim(),
        rollNumber: _rollController.text.trim(),
        registrationNumber: _regController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        department: _selectedDepartment,
        semester: _selectedSemester,
        sessionYear: _sessionController.text.trim(),
        gender: _selectedGender,
        cgpa: cgpaValue,
        address: _addressController.text.trim(),
      );
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          provider.isOnline
              ? 'Saved locally & syncing to cloud...'
              : 'Saved offline in local storage (Pending sync).',
        ),
        backgroundColor: const Color(0xFF15803D),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = context.watch<StudentProvider>().isOnline;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Student Record' : 'Register New Student'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isOnline
                            ? const Color(0xFFEFF6FF)
                            : const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isOnline
                              ? const Color(0xFFBFDBFE)
                              : const Color(0xFFFDE68A),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isOnline
                                ? Icons.cloud_sync_outlined
                                : Icons.offline_pin_outlined,
                            color: isOnline
                                ? AppTheme.primaryIndigo
                                : const Color(0xFFB45309),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              isOnline
                                  ? 'Online Mode: Record saves immediately to Local Storage and syncs automatically to the cloud.'
                                  : 'Offline Mode: Record will be safely stored locally and synced automatically once internet returns.',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: isOnline
                                    ? const Color(0xFF1E3A8A)
                                    : const Color(0xFF92400E),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Personal & Academic Details',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textDark,
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'Full Name *',
                                hintText: 'e.g., Muhammad Usman',
                                prefixIcon: Icon(Icons.person_outline),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().length < 3) {
                                  return 'Enter student full name (min 3 characters)';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _rollController,
                                    textCapitalization:
                                        TextCapitalization.characters,
                                    decoration: const InputDecoration(
                                      labelText: 'Roll Number *',
                                      hintText: 'e.g., CS-2024-001',
                                      prefixIcon: Icon(Icons.badge_outlined),
                                    ),
                                    validator: (v) {
                                      if (v == null || v.trim().isEmpty) {
                                        return 'Required';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: TextFormField(
                                    controller: _regController,
                                    textCapitalization:
                                        TextCapitalization.characters,
                                    decoration: const InputDecoration(
                                      labelText: 'Registration No *',
                                      hintText: 'e.g., REG-2024-9910',
                                      prefixIcon: Icon(Icons.numbers_outlined),
                                    ),
                                    validator: (v) {
                                      if (v == null || v.trim().isEmpty) {
                                        return 'Required';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<String>(
                              value: _selectedDepartment,
                              decoration: const InputDecoration(
                                labelText: 'Department *',
                                prefixIcon: Icon(Icons.account_balance_outlined),
                              ),
                              items: _departmentOptions
                                  .map((d) => DropdownMenuItem(
                                        value: d,
                                        child: Text(d),
                                      ))
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedDepartment = val);
                                }
                              },
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<int>(
                                    value: _selectedSemester,
                                    decoration: const InputDecoration(
                                      labelText: 'Semester *',
                                      prefixIcon: Icon(Icons.layers_outlined),
                                    ),
                                    items: List.generate(
                                      8,
                                      (i) => DropdownMenuItem(
                                        value: i + 1,
                                        child: Text('Semester ${i + 1}'),
                                      ),
                                    ),
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(() => _selectedSemester = val);
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: TextFormField(
                                    controller: _cgpaController,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                            decimal: true),
                                    decoration: const InputDecoration(
                                      labelText: 'CGPA (Optional)',
                                      hintText: '0.00 - 4.00',
                                      prefixIcon:
                                          Icon(Icons.star_outline_rounded),
                                    ),
                                    validator: (v) {
                                      if (v == null || v.trim().isEmpty) {
                                        return null;
                                      }
                                      final val = double.tryParse(v.trim());
                                      if (val == null || val < 0 || val > 4.0) {
                                        return '0.00 to 4.00';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _sessionController,
                                    decoration: const InputDecoration(
                                      labelText: 'Session Year',
                                      hintText: 'e.g., 2024-2028',
                                      prefixIcon:
                                          Icon(Icons.calendar_today_outlined),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    value: _selectedGender,
                                    decoration: const InputDecoration(
                                      labelText: 'Gender',
                                      prefixIcon: Icon(Icons.wc_outlined),
                                    ),
                                    items: _genderOptions
                                        .map((g) => DropdownMenuItem(
                                              value: g,
                                              child: Text(g),
                                            ))
                                        .toList(),
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(() => _selectedGender = val);
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Contact Information',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textDark,
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'Phone Number *',
                                hintText: 'e.g., +92 300 1234567',
                                prefixIcon: Icon(Icons.phone_outlined),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().length < 7) {
                                  return 'Enter a valid phone number';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Email Address',
                                hintText: 'student@university.edu',
                                prefixIcon: Icon(Icons.email_outlined),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return null;
                                final emailRegex =
                                    RegExp(r'^[^@]+@[^@]+\.[^@]+$');
                                if (!emailRegex.hasMatch(v.trim())) {
                                  return 'Enter a valid email address';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _addressController,
                              maxLines: 2,
                              decoration: const InputDecoration(
                                labelText: 'Residential Address',
                                hintText: 'City, Street, Hostel/House No.',
                                prefixIcon: Icon(Icons.location_on_outlined),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    SizedBox(
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: _isSaving ? null : _submit,
                        icon: _isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save_rounded),
                        label: Text(
                          isEditing
                              ? 'Update Student Record'
                              : 'Save Student Record',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
