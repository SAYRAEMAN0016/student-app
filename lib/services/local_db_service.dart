import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/student_model.dart';

class LocalDbService {
  static final LocalDbService instance = LocalDbService._internal();
  LocalDbService._internal();

  static const String _storageKey = 'student_record_hub_local_db_v2';

  Future<List<Student>> _readAllRaw() async {
    final prefs = await SharedPreferences.getInstance();
    final rawJson = prefs.getString(_storageKey);
    if (rawJson == null || rawJson.isEmpty) return [];

    try {
      final List<dynamic> decoded = jsonDecode(rawJson) as List<dynamic>;
      return decoded
          .map((e) => Student.fromLocalMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _writeAllRaw(List<Student> records) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(records.map((s) => s.toLocalMap()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  Future<List<Student>> getActiveStudents() async {
    final all = await _readAllRaw();
    final active = all.where((s) => !s.isDeleted).toList();
    active.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return active;
  }

  Future<List<Student>> getUnsyncedStudents() async {
    final all = await _readAllRaw();
    final unsynced =
        all.where((s) => s.syncStatus != SyncStatus.synced).toList();
    unsynced.sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
    return unsynced;
  }

  Future<String?> checkDuplicateIdentifiers({
    required String rollNumber,
    required String registrationNumber,
    String? excludeId,
  }) async {
    final active = await getActiveStudents();
    final cleanRoll = rollNumber.trim().toLowerCase();
    final cleanReg = registrationNumber.trim().toLowerCase();

    for (final s in active) {
      if (excludeId != null && s.id == excludeId) continue;
      if (s.rollNumber.trim().toLowerCase() == cleanRoll) {
        return 'Roll Number "$rollNumber" already exists.';
      }
      if (s.registrationNumber.trim().toLowerCase() == cleanReg) {
        return 'Registration Number "$registrationNumber" already exists.';
      }
    }
    return null;
  }

  Future<void> upsertStudent(Student student) async {
    final all = await _readAllRaw();
    final index = all.indexWhere((s) => s.id == student.id);
    if (index >= 0) {
      all[index] = student;
    } else {
      all.add(student);
    }
    await _writeAllRaw(all);
  }

  Future<void> updateSyncStatus(
    String id,
    SyncStatus status, {
    String? errorMessage,
  }) async {
    final all = await _readAllRaw();
    final index = all.indexWhere((s) => s.id == id);
    if (index >= 0) {
      all[index] = all[index].copyWith(
        syncStatus: status,
        syncError: errorMessage,
      );
      await _writeAllRaw(all);
    }
  }

  Future<void> markStudentDeleted(String id) async {
    final all = await _readAllRaw();
    final index = all.indexWhere((s) => s.id == id);
    if (index >= 0) {
      all[index] = all[index].copyWith(
        isDeleted: true,
        syncStatus: SyncStatus.pending,
        updatedAt: DateTime.now(),
        syncError: null,
      );
      await _writeAllRaw(all);
    }
  }

  Future<void> hardDeleteStudent(String id) async {
    final all = await _readAllRaw();
    all.removeWhere((s) => s.id == id);
    await _writeAllRaw(all);
  }

  Future<void> mergeCloudRecords(List<Student> cloudStudents) async {
    final all = await _readAllRaw();
    final mapById = {for (final s in all) s.id: s};

    for (final remote in cloudStudents) {
      final local = mapById[remote.id];
      if (local == null) {
        if (!remote.isDeleted) {
          mapById[remote.id] = remote.copyWith(syncStatus: SyncStatus.synced);
        }
      } else if (local.syncStatus == SyncStatus.synced) {
        if (remote.isDeleted) {
          mapById.remove(remote.id);
        } else if (remote.updatedAt.isAfter(local.updatedAt)) {
          mapById[remote.id] = remote.copyWith(syncStatus: SyncStatus.synced);
        }
      }
    }

    await _writeAllRaw(mapById.values.toList());
  }
}
