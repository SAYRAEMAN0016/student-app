import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/student_model.dart';
import '../providers/student_provider.dart';
import '../services/cloud_config.dart';
import '../theme/app_theme.dart';
import '../widgets/student_card.dart';
import 'student_detail_screen.dart';
import 'student_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showCloudSettingsDialog(BuildContext context) {
    final provider = context.read<StudentProvider>();
    final urlCtrl = TextEditingController(text: CloudConfig.supabaseUrl);
    final keyCtrl = TextEditingController(text: CloudConfig.supabaseKey);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.cloud_outlined, color: AppTheme.primaryIndigo),
              SizedBox(width: 10),
              Text('Cloud & Sync Controls'),
            ],
          ),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 440,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Test Offline & Sync States (Evaluation Controls):',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Simulate Offline Mode',
                        style: TextStyle(fontSize: 14)),
                    subtitle: const Text(
                      'Queue new/edited records locally as Pending until turned back on.',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: provider.manualOfflineSimulation,
                    onChanged: (val) {
                      provider.toggleOfflineSimulation(val);
                      setDialogState(() {});
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Simulate Cloud Sync Failure',
                        style: TextStyle(fontSize: 14)),
                    subtitle: const Text(
                      'Force cloud uploads to fail so you can verify Failed badge & retry.',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: provider.simulateCloudFailure,
                    onChanged: (val) {
                      provider.toggleSimulateCloudFailure(val);
                      setDialogState(() {});
                    },
                  ),
                  const Divider(height: 24),
                  const Text(
                    'Live Supabase Connection:',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Paste your Supabase Project URL and Anon / Publishable API Key from Project Settings -> API:',
                    style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: urlCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Supabase Project URL',
                      hintText: 'https://xyzcompany.supabase.co',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: keyCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Supabase Anon / Publishable Key',
                      hintText: 'eyJhbGci... or sb_publishable_...',
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
            ElevatedButton(
              onPressed: () async {
                await provider.updateCloudCredentials(
                    urlCtrl.text, keyCtrl.text);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save & Sync'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Student student) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Student Record?'),
        content: Text(
          'Are you sure you want to delete ${student.name} (${student.rollNumber})? '
          'If offline, deletion will be queued and synced to the cloud automatically when online.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<StudentProvider>().deleteStudent(student.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Student record deleted.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudentProvider>();
    final students = provider.filteredStudents;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryIndigo.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.school_rounded,
                color: AppTheme.primaryIndigo,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            const Flexible(
              child: Text(
                'Student Record Hub',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: provider.isOnline
                  ? const Color(0xFFDCFCE7)
                  : const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  provider.isOnline ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                  size: 14,
                  color: provider.isOnline
                      ? const Color(0xFF15803D)
                      : const Color(0xFFB45309),
                ),
                const SizedBox(width: 5),
                Text(
                  provider.isOnline ? 'Online' : 'Offline',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: provider.isOnline
                        ? const Color(0xFF15803D)
                        : const Color(0xFFB45309),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            tooltip: 'Sync Now',
            onPressed: provider.isSyncing
                ? null
                : () => provider.syncPendingRecords(),
            icon: provider.isSyncing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync_rounded),
          ),
          IconButton(
            tooltip: 'Cloud & Offline Simulation Settings',
            onPressed: () => _showCloudSettingsDialog(context),
            icon: const Icon(Icons.tune_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            title: 'Total Students',
                            count: provider.totalCount,
                            icon: Icons.people_alt_rounded,
                            color: AppTheme.primaryIndigo,
                            isSelected: provider.selectedSyncFilter == null,
                            onTap: () => provider.setSyncFilter(null),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatCard(
                            title: 'Synced',
                            count: provider.syncedCount,
                            icon: Icons.cloud_done_rounded,
                            color: const Color(0xFF16A34A),
                            isSelected:
                                provider.selectedSyncFilter == SyncStatus.synced,
                            onTap: () => provider.setSyncFilter(
                              provider.selectedSyncFilter == SyncStatus.synced
                                  ? null
                                  : SyncStatus.synced,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatCard(
                            title: 'Pending',
                            count: provider.pendingCount,
                            icon: Icons.schedule_rounded,
                            color: const Color(0xFFD97706),
                            isSelected:
                                provider.selectedSyncFilter == SyncStatus.pending,
                            onTap: () => provider.setSyncFilter(
                              provider.selectedSyncFilter == SyncStatus.pending
                                  ? null
                                  : SyncStatus.pending,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatCard(
                            title: 'Failed',
                            count: provider.failedCount,
                            icon: Icons.error_outline_rounded,
                            color: const Color(0xFFDC2626),
                            isSelected:
                                provider.selectedSyncFilter == SyncStatus.failed,
                            onTap: () => provider.setSyncFilter(
                              provider.selectedSyncFilter == SyncStatus.failed
                                  ? null
                                  : SyncStatus.failed,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: _searchController,
                            onChanged: provider.setSearchQuery,
                            decoration: InputDecoration(
                              hintText:
                                  'Search by name, roll no, registration no, or phone...',
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear_rounded),
                                      onPressed: () {
                                        _searchController.clear();
                                        provider.setSearchQuery('');
                                      },
                                    )
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: DropdownButtonFormField<String>(
                            value: provider.selectedDepartment,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.filter_list_rounded),
                              contentPadding:
                                  EdgeInsets.symmetric(horizontal: 12),
                            ),
                            items: provider.departments
                                .map((dept) => DropdownMenuItem(
                                      value: dept,
                                      child: Text(
                                        dept,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ))
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                provider.setDepartmentFilter(val);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    if (provider.lastSyncedAt != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              CloudConfig.isLiveSupabaseConfigured
                                  ? 'Cloud Target: Live Supabase'
                                  : 'Cloud Target: Built-in Sync Engine (Add Supabase URL & Key via tune icon)',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppTheme.textMuted,
                              ),
                            ),
                            Text(
                              'Last sync: ${DateFormat('hh:mm:ss a').format(provider.lastSyncedAt!)}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: provider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : students.isEmpty
                        ? _EmptyState(
                            hasAnyRecords: provider.allStudents.isNotEmpty,
                            onSeedSample: () => provider.seedSampleData(),
                            onAddStudent: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const StudentFormScreen(),
                                ),
                              );
                            },
                          )
                        : RefreshIndicator(
                            onRefresh: () => provider.syncPendingRecords(),
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 6, 16, 90),
                              itemCount: students.length,
                              itemBuilder: (context, index) {
                                final student = students[index];
                                return StudentCard(
                                  student: student,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => StudentDetailScreen(
                                            student: student),
                                      ),
                                    );
                                  },
                                  onEdit: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => StudentFormScreen(
                                            existingStudent: student),
                                      ),
                                    );
                                  },
                                  onDelete: () =>
                                      _confirmDelete(context, student),
                                );
                              },
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const StudentFormScreen(),
            ),
          );
        },
        backgroundColor: AppTheme.primaryIndigo,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text(
          'Add Student',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final int count;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _StatCard({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : AppTheme.surfaceWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? color : AppTheme.borderLight,
            width: isSelected ? 1.6 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, size: 18, color: color),
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.textMuted,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool hasAnyRecords;
  final VoidCallback onSeedSample;
  final VoidCallback onAddStudent;

  const _EmptyState({
    required this.hasAnyRecords,
    required this.onSeedSample,
    required this.onAddStudent,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.primaryIndigo.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.folder_shared_outlined,
                size: 48,
                color: AppTheme.primaryIndigo,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              hasAnyRecords
                  ? 'No matching student records'
                  : 'No Student Records Yet',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasAnyRecords
                  ? 'Try adjusting your search query or department/sync filter.'
                  : 'Add your first student record or load sample university records to test offline persistence & cloud sync.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppTheme.textMuted,
              ),
            ),
            if (!hasAnyRecords) ...[
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: onAddStudent,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add First Student'),
                  ),
                  OutlinedButton.icon(
                    onPressed: onSeedSample,
                    icon: const Icon(Icons.auto_awesome_outlined),
                    label: const Text('Load 3 Sample Records'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
