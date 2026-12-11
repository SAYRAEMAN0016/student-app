import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/student_model.dart';
import '../theme/app_theme.dart';
import '../widgets/sync_status_badge.dart';
import 'student_form_screen.dart';

class StudentDetailScreen extends StatelessWidget {
  final Student student;

  const StudentDetailScreen({super.key, required this.student});

  @override
  Widget build(BuildContext context) {
    final formattedDate =
        DateFormat('MMM dd, yyyy • hh:mm a').format(student.updatedAt);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Profile'),
        actions: [
          IconButton(
            tooltip: 'Edit Record',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => StudentFormScreen(existingStudent: student),
                ),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor:
                              AppTheme.primaryIndigo.withOpacity(0.12),
                          child: Text(
                            student.name.isNotEmpty
                                ? student.name[0].toUpperCase()
                                : 'S',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryIndigo,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          student.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textDark,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${student.department} • Semester ${student.semester}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppTheme.textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SyncStatusBadge(status: student.syncStatus),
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
                          'Academic Identifiers',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _DetailRow(
                            icon: Icons.badge_outlined,
                            label: 'Roll Number',
                            value: student.rollNumber),
                        _DetailRow(
                            icon: Icons.numbers_outlined,
                            label: 'Registration No',
                            value: student.registrationNumber),
                        _DetailRow(
                            icon: Icons.calendar_today_outlined,
                            label: 'Session',
                            value: student.sessionYear.isNotEmpty
                                ? student.sessionYear
                                : 'Not Specified'),
                        _DetailRow(
                            icon: Icons.wc_outlined,
                            label: 'Gender',
                            value: student.gender.isNotEmpty
                                ? student.gender
                                : 'Not Specified'),
                        _DetailRow(
                            icon: Icons.star_outline_rounded,
                            label: 'CGPA',
                            value: student.cgpa > 0
                                ? '${student.cgpa.toStringAsFixed(2)} / 4.00'
                                : 'Not Recorded'),
                        _DetailRow(
                            icon: Icons.fingerprint_outlined,
                            label: 'Sync UUID',
                            value: student.id),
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
                          'Contact & Synchronization Metadata',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _DetailRow(
                            icon: Icons.phone_outlined,
                            label: 'Phone',
                            value: student.phone),
                        _DetailRow(
                            icon: Icons.email_outlined,
                            label: 'Email',
                            value: student.email.isNotEmpty
                                ? student.email
                                : 'Not Provided'),
                        _DetailRow(
                            icon: Icons.location_on_outlined,
                            label: 'Address',
                            value: student.address.isNotEmpty
                                ? student.address
                                : 'Not Provided'),
                        _DetailRow(
                            icon: Icons.update_outlined,
                            label: 'Last Modified',
                            value: formattedDate),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppTheme.primaryIndigo),
          const SizedBox(width: 12),
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textMuted,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppTheme.textDark,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
