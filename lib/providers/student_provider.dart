import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/student_model.dart';
import '../services/cloud_config.dart';
import '../services/cloud_sync_service.dart';
import '../services/local_db_service.dart';

class StudentProvider extends ChangeNotifier {
  final LocalDbService _localDb = LocalDbService.instance;
  final CloudSyncService _cloudSync = CloudSyncService.instance;
  final Uuid _uuid = const Uuid();

  List<Student> _students = [];
  List<String> _cloudDepartments = [];
  bool _isLoading = true;
  bool _isOnline = true;
  bool _manualOfflineSimulation = false;
  bool _isSyncing = false;
  String _searchQuery = '';
  String _selectedDepartment = 'All';
  SyncStatus? _selectedSyncFilter;
  DateTime? _lastSyncedAt;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySub;
  Timer? _periodicSyncTimer;

  List<Student> get allStudents => _students;
  bool get isLoading => _isLoading;
  bool get isOnline => _isOnline && !_manualOfflineSimulation;
  bool get manualOfflineSimulation => _manualOfflineSimulation;
  bool get isSyncing => _isSyncing;
  String get searchQuery => _searchQuery;
  String get selectedDepartment => _selectedDepartment;
  SyncStatus? get selectedSyncFilter => _selectedSyncFilter;
  DateTime? get lastSyncedAt => _lastSyncedAt;
  bool get simulateCloudFailure => _cloudSync.simulateCloudFailure;

  List<String> get departments {
    final set = <String>{
      'All',
      'Computer Science',
      'Software Engineering',
      'Data Science',
      'Electrical Engineering',
      'Mechanical Engineering',
      'Business Administration',
      'Mathematics',
    };
    set.addAll(_cloudDepartments);
    for (final s in _students) {
      if (s.department.trim().isNotEmpty) {
        set.add(s.department.trim());
      }
    }
    return set.toList();
  }

  List<Student> get filteredStudents {
    return _students.where((student) {
      final matchesDept = _selectedDepartment == 'All' ||
          student.department.toLowerCase() == _selectedDepartment.toLowerCase();
      final matchesSync =
          _selectedSyncFilter == null || student.syncStatus == _selectedSyncFilter;
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          student.name.toLowerCase().contains(q) ||
          student.rollNumber.toLowerCase().contains(q) ||
          student.registrationNumber.toLowerCase().contains(q) ||
          student.department.toLowerCase().contains(q) ||
          student.sessionYear.toLowerCase().contains(q) ||
          student.email.toLowerCase().contains(q) ||
          student.phone.toLowerCase().contains(q);
      return matchesDept && matchesSync && matchesQuery;
    }).toList();
  }

  int get totalCount => _students.length;
  int get syncedCount =>
      _students.where((s) => s.syncStatus == SyncStatus.synced).length;
  int get pendingCount => _students
      .where((s) =>
          s.syncStatus == SyncStatus.pending || s.syncStatus == SyncStatus.syncing)
      .length;
  int get failedCount =>
      _students.where((s) => s.syncStatus == SyncStatus.failed).length;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    await _recoverInterruptedSyncs();
    await loadLocalStudents();
    _isLoading = false;
    notifyListeners();

    try {
      final initialResults = await Connectivity().checkConnectivity();
      _isOnline = _hasNetwork(initialResults);
    } catch (_) {
      _isOnline = true;
    }
    notifyListeners();

    _connectivitySub = Connectivity()
        .onConnectivityChanged
        .listen((List<ConnectivityResult> results) {
      final nowOnline = _hasNetwork(results);
      final wasOffline = !_isOnline;
      _isOnline = nowOnline;
      notifyListeners();

      if (nowOnline && !_manualOfflineSimulation) {
        if (wasOffline || pendingCount > 0 || failedCount > 0) {
          syncPendingRecords();
        }
      }
    });

    _periodicSyncTimer = Timer.periodic(const Duration(seconds: 25), (_) {
      if (isOnline && !_isSyncing) {
        syncPendingRecords(silent: true);
      }
    });

    if (isOnline) {
      await syncPendingRecords();
    }
  }

  bool _hasNetwork(List<ConnectivityResult> results) {
    return results.any((r) =>
        r == ConnectivityResult.wifi ||
        r == ConnectivityResult.mobile ||
        r == ConnectivityResult.ethernet ||
        r == ConnectivityResult.vpn);
  }

  Future<void> _recoverInterruptedSyncs() async {
    final unsynced = await _localDb.getUnsyncedStudents();
    for (final s in unsynced) {
      if (s.syncStatus == SyncStatus.syncing) {
        await _localDb.updateSyncStatus(s.id, SyncStatus.pending);
      }
    }
  }

  Future<void> loadLocalStudents() async {
    _students = await _localDb.getActiveStudents();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setDepartmentFilter(String dept) {
    _selectedDepartment = dept;
    notifyListeners();
  }

  void setSyncFilter(SyncStatus? status) {
    _selectedSyncFilter = status;
    notifyListeners();
  }

  void toggleOfflineSimulation(bool offline) {
    _manualOfflineSimulation = offline;
    notifyListeners();
    if (!offline && _isOnline) {
      syncPendingRecords();
    }
  }

  void toggleSimulateCloudFailure(bool fail) {
    _cloudSync.simulateCloudFailure = fail;
    notifyListeners();
  }

  Future<void> updateCloudCredentials(String url, String key) async {
    CloudConfig.supabaseUrl = url.trim();
    CloudConfig.supabaseKey = key.trim();
    await _cloudSync.getClient();
    notifyListeners();
    if (isOnline) {
      await syncPendingRecords();
    }
  }

  Future<String?> addStudent({
    required String name,
    required String rollNumber,
    required String registrationNumber,
    required String email,
    required String phone,
    required String department,
    required int semester,
    String sessionYear = '',
    String gender = '',
    required double cgpa,
    required String address,
  }) async {
    final duplicateError = await _localDb.checkDuplicateIdentifiers(
      rollNumber: rollNumber,
      registrationNumber: registrationNumber,
    );
    if (duplicateError != null) return duplicateError;

    final newStudent = Student(
      id: _uuid.v4(),
      name: name.trim(),
      rollNumber: rollNumber.trim().toUpperCase(),
      registrationNumber: registrationNumber.trim().toUpperCase(),
      email: email.trim(),
      phone: phone.trim(),
      department: department.trim(),
      semester: semester,
      sessionYear: sessionYear.trim(),
      gender: gender.trim(),
      cgpa: cgpa,
      address: address.trim(),
      syncStatus: SyncStatus.pending,
      updatedAt: DateTime.now(),
    );

    await _localDb.upsertStudent(newStudent);
    await loadLocalStudents();

    if (isOnline) {
      unawaited(syncPendingRecords());
    }
    return null;
  }

  Future<String?> updateStudent(Student updated) async {
    final duplicateError = await _localDb.checkDuplicateIdentifiers(
      rollNumber: updated.rollNumber,
      registrationNumber: updated.registrationNumber,
      excludeId: updated.id,
    );
    if (duplicateError != null) return duplicateError;

    final record = updated.copyWith(
      rollNumber: updated.rollNumber.trim().toUpperCase(),
      registrationNumber: updated.registrationNumber.trim().toUpperCase(),
      syncStatus: SyncStatus.pending,
      updatedAt: DateTime.now(),
      syncError: null,
    );

    await _localDb.upsertStudent(record);
    await loadLocalStudents();

    if (isOnline) {
      unawaited(syncPendingRecords());
    }
    return null;
  }

  Future<void> deleteStudent(String id) async {
    await _localDb.markStudentDeleted(id);
    await loadLocalStudents();

    if (isOnline) {
      unawaited(syncPendingRecords());
    }
  }

  Future<void> seedSampleData() async {
    final samples = [
      {
        'name': 'Ayesha Tariq',
        'roll': 'CS-2023-014',
        'reg': 'REG-2023-8841',
        'email': 'ayesha.tariq@university.edu',
        'phone': '+92 300 4128910',
        'dept': 'Computer Science',
        'sem': 6,
        'session': '2023-2027',
        'gender': 'Female',
        'cgpa': 3.84,
        'addr': 'Block B, Johar Town, Lahore',
      },
      {
        'name': 'Bilal Ahmed Khan',
        'roll': 'SE-2024-042',
        'reg': 'REG-2024-1092',
        'email': 'bilal.khan@university.edu',
        'phone': '+92 321 7894512',
        'dept': 'Software Engineering',
        'sem': 4,
        'session': '2024-2028',
        'gender': 'Male',
        'cgpa': 3.52,
        'addr': 'Satellite Town, Rawalpindi',
      },
      {
        'name': 'Zainab Fatima',
        'roll': 'DS-2022-009',
        'reg': 'REG-2022-5530',
        'email': 'zainab.fatima@university.edu',
        'phone': '+92 333 9012345',
        'dept': 'Data Science',
        'sem': 8,
        'session': '2022-2026',
        'gender': 'Female',
        'cgpa': 3.91,
        'addr': 'PECHS Block 6, Karachi',
      },
    ];

    for (final s in samples) {
      await addStudent(
        name: s['name'] as String,
        rollNumber: s['roll'] as String,
        registrationNumber: s['reg'] as String,
        email: s['email'] as String,
        phone: s['phone'] as String,
        department: s['dept'] as String,
        semester: s['sem'] as int,
        sessionYear: s['session'] as String,
        gender: s['gender'] as String,
        cgpa: s['cgpa'] as double,
        address: s['addr'] as String,
      );
    }
  }

  Future<void> syncPendingRecords({bool silent = false}) async {
    if (_isSyncing) return;

    final unsynced = await _localDb.getUnsyncedStudents();
    if (!isOnline) {
      return;
    }

    _isSyncing = true;
    notifyListeners();

    try {
      for (final record in unsynced) {
        await _localDb.updateSyncStatus(record.id, SyncStatus.syncing);
        await loadLocalStudents();

        try {
          await _cloudSync.pushStudentRecord(record);

          if (record.isDeleted) {
            await _localDb.hardDeleteStudent(record.id);
          } else {
            await _localDb.updateSyncStatus(
              record.id,
              SyncStatus.synced,
              errorMessage: null,
            );
          }
        } catch (e) {
          await _localDb.updateSyncStatus(
            record.id,
            SyncStatus.failed,
            errorMessage: e.toString().replaceFirst('Exception: ', ''),
          );
        }
        await loadLocalStudents();
      }

      if (CloudConfig.isLiveSupabaseConfigured && !_cloudSync.simulateCloudFailure) {
        try {
          _cloudDepartments = await _cloudSync.fetchDepartmentNames();
          final remoteRecords = await _cloudSync.pullAllRecords();
          await _localDb.mergeCloudRecords(remoteRecords);
          await loadLocalStudents();
        } catch (_) {}
      }

      _lastSyncedAt = DateTime.now();
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    _periodicSyncTimer?.cancel();
    super.dispose();
  }
}
