import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/student_model.dart';
import 'cloud_config.dart';

class CloudSyncService {
  static final CloudSyncService instance = CloudSyncService._internal();
  CloudSyncService._internal();

  SupabaseClient? _client;
  String? _configuredUrl;
  String? _configuredKey;
  bool simulateCloudFailure = false;

  final Map<String, Map<String, dynamic>> _mockCloudTable = {};

  Future<SupabaseClient?> getClient() async {
    if (!CloudConfig.isLiveSupabaseConfigured) {
      _client = null;
      return null;
    }

    final url = CloudConfig.supabaseUrl.trim();
    final key = CloudConfig.supabaseKey.trim();

    if (_client != null && _configuredUrl == url && _configuredKey == key) {
      return _client;
    }

    try {
      await Supabase.initialize(
        url: url,
        anonKey: key,
      );
      _client = Supabase.instance.client;
    } catch (_) {
      // If Supabase was already initialized once, construct a direct client
      // using the updated URL & key so runtime credential updates work cleanly.
      _client = SupabaseClient(url, key);
    }

    _configuredUrl = url;
    _configuredKey = key;
    return _client;
  }

  Future<List<String>> fetchDepartmentNames() async {
    final client = await getClient();
    if (client == null) return [];
    final rows = await client.from('departments').select('name');
    return (rows as List<dynamic>)
        .map((r) => (Map<String, dynamic>.from(r)['name'] ?? '').toString())
        .where((name) => name.isNotEmpty)
        .toList();
  }

  Future<void> pushStudentRecord(Student student) async {
    if (simulateCloudFailure) {
      await Future.delayed(const Duration(milliseconds: 500));
      throw Exception('Simulated Cloud Server Timeout (503)');
    }

    final client = await getClient();
    if (client != null) {
      await client
          .from('students')
          .upsert(student.toCloudMap(), onConflict: 'id');
    } else {
      await Future.delayed(const Duration(milliseconds: 550));
      _mockCloudTable[student.id] = student.toCloudMap();
    }
  }

  Future<List<Student>> pullAllRecords() async {
    if (simulateCloudFailure) {
      throw Exception('Simulated Cloud Fetch Failure');
    }

    final client = await getClient();
    if (client != null) {
      final response = await client
          .from('students')
          .select()
          .order('updated_at', ascending: false);
      return (response as List<dynamic>)
          .map((row) => Student.fromCloudMap(Map<String, dynamic>.from(row)))
          .toList();
    } else {
      await Future.delayed(const Duration(milliseconds: 350));
      return _mockCloudTable.values
          .map((row) => Student.fromCloudMap(Map<String, dynamic>.from(row)))
          .toList();
    }
  }
}
