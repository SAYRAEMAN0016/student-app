enum SyncStatus {
  pending,
  syncing,
  synced,
  failed;

  String get label {
    switch (this) {
      case SyncStatus.pending:
        return 'Pending';
      case SyncStatus.syncing:
        return 'Syncing';
      case SyncStatus.synced:
        return 'Synced';
      case SyncStatus.failed:
        return 'Failed';
    }
  }

  static SyncStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'syncing':
        return SyncStatus.syncing;
      case 'synced':
        return SyncStatus.synced;
      case 'failed':
        return SyncStatus.failed;
      case 'pending':
      default:
        return SyncStatus.pending;
    }
  }
}

class Student {
  final String id;
  final String name;
  final String rollNumber;
  final String registrationNumber;
  final String email;
  final String phone;
  final String department;
  final int semester;
  final String sessionYear;
  final String gender;
  final double cgpa;
  final String address;
  final SyncStatus syncStatus;
  final bool isDeleted;
  final DateTime updatedAt;
  final String? syncError;

  Student({
    required this.id,
    required this.name,
    required this.rollNumber,
    required this.registrationNumber,
    required this.email,
    required this.phone,
    required this.department,
    required this.semester,
    this.sessionYear = '',
    this.gender = '',
    this.cgpa = 0.0,
    this.address = '',
    this.syncStatus = SyncStatus.pending,
    this.isDeleted = false,
    required this.updatedAt,
    this.syncError,
  });

  Student copyWith({
    String? id,
    String? name,
    String? rollNumber,
    String? registrationNumber,
    String? email,
    String? phone,
    String? department,
    int? semester,
    String? sessionYear,
    String? gender,
    double? cgpa,
    String? address,
    SyncStatus? syncStatus,
    bool? isDeleted,
    DateTime? updatedAt,
    String? syncError,
  }) {
    return Student(
      id: id ?? this.id,
      name: name ?? this.name,
      rollNumber: rollNumber ?? this.rollNumber,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      department: department ?? this.department,
      semester: semester ?? this.semester,
      sessionYear: sessionYear ?? this.sessionYear,
      gender: gender ?? this.gender,
      cgpa: cgpa ?? this.cgpa,
      address: address ?? this.address,
      syncStatus: syncStatus ?? this.syncStatus,
      isDeleted: isDeleted ?? this.isDeleted,
      updatedAt: updatedAt ?? this.updatedAt,
      syncError: syncError,
    );
  }

  Map<String, dynamic> toLocalMap() {
    return {
      'id': id,
      'name': name,
      'roll_number': rollNumber,
      'registration_number': registrationNumber,
      'email': email,
      'phone': phone,
      'department': department,
      'semester': semester,
      'session_year': sessionYear,
      'gender': gender,
      'cgpa': cgpa,
      'address': address,
      'sync_status': syncStatus.name,
      'is_deleted': isDeleted,
      'updated_at': updatedAt.toIso8601String(),
      'sync_error': syncError,
    };
  }

  factory Student.fromLocalMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'] as String,
      name: map['name'] as String,
      rollNumber: map['roll_number'] as String,
      registrationNumber: map['registration_number'] as String,
      email: (map['email'] ?? '') as String,
      phone: (map['phone'] ?? '') as String,
      department: map['department'] as String,
      semester: (map['semester'] as num).toInt(),
      sessionYear: (map['session_year'] ?? '') as String,
      gender: (map['gender'] ?? '') as String,
      cgpa: ((map['cgpa'] ?? 0.0) as num).toDouble(),
      address: (map['address'] ?? '') as String,
      syncStatus: SyncStatus.fromString((map['sync_status'] ?? 'pending') as String),
      isDeleted: (map['is_deleted'] ?? false) == true,
      updatedAt: DateTime.tryParse((map['updated_at'] ?? '') as String) ?? DateTime.now(),
      syncError: map['sync_error'] as String?,
    );
  }

  Map<String, dynamic> toCloudMap() {
    return {
      'id': id,
      'name': name,
      'roll_number': rollNumber,
      'registration_number': registrationNumber,
      'email': email,
      'phone': phone,
      'department': department,
      'semester': semester,
      'session_year': sessionYear,
      'gender': gender,
      'cgpa': cgpa,
      'address': address,
      'is_deleted': isDeleted,
      'updated_at': updatedAt.toUtc().toIso8601String(),
    };
  }

  factory Student.fromCloudMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'] as String,
      name: map['name'] as String,
      rollNumber: map['roll_number'] as String,
      registrationNumber: map['registration_number'] as String,
      email: (map['email'] ?? '') as String,
      phone: (map['phone'] ?? '') as String,
      department: map['department'] as String,
      semester: (map['semester'] as num).toInt(),
      sessionYear: (map['session_year'] ?? '') as String,
      gender: (map['gender'] ?? '') as String,
      cgpa: ((map['cgpa'] ?? 0.0) as num).toDouble(),
      address: (map['address'] ?? '') as String,
      syncStatus: SyncStatus.synced,
      isDeleted: (map['is_deleted'] ?? false) as bool,
      updatedAt: DateTime.tryParse((map['updated_at'] ?? '') as String)?.toLocal() ??
          DateTime.now(),
    );
  }
}
