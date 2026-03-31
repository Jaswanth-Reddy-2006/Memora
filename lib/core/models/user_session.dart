class EmergencyContact {
  final String name;
  final String phone;
  final String relationship;

  EmergencyContact({required this.name, required this.phone, required this.relationship});

  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    return EmergencyContact(
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      relationship: json['relationship'] ?? '',
    );
  }
}

class UserSession {
  final String id;
  final String role; // 'patient' | 'caregiver'
  final String name;
  final String patientName;
  final String? linkedPatientId;
  final String? linkedCaregiverId;
  final List<EmergencyContact> emergencyContacts;
  DateTime lastActiveAt;
  String lastCompletedTask;

  UserSession({
    required this.id,
    required this.role,
    required this.name,
    required this.patientName,
    this.linkedPatientId,
    this.linkedCaregiverId,
    this.emergencyContacts = const [],
    DateTime? lastActiveAt,
    this.lastCompletedTask = 'Nothing yet',
  }) : lastActiveAt = lastActiveAt ?? DateTime.now();

  bool get isPatient => role == 'patient';
  bool get isCaregiver => role == 'caregiver';

  String get lastActiveLabel {
    final diff = DateTime.now().difference(lastActiveAt);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hr ago';
    return '${diff.inDays} day(s) ago';
  }
}

