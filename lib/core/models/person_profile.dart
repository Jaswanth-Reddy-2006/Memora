class PersonProfile {
  final String? id;
  final String name;
  final String relationship;
  final String notes;
  final String photoData;
  final int importanceLevel;
  final DateTime? lastSeen;
  final int interactionCount;
  final String patientId;

  final bool isWarning;
  final bool isVerified;

  PersonProfile({
    this.id,
    required this.name,
    required this.relationship,
    this.notes = '',
    this.photoData = '',
    this.importanceLevel = 3,
    this.lastSeen,
    this.interactionCount = 0,
    this.isWarning = false,
    this.isVerified = true,
    required this.patientId,
  });

  factory PersonProfile.fromJson(Map<String, dynamic> json) {
    return PersonProfile(
      id: json['_id'],
      name: json['name'] ?? '',
      relationship: json['relationship'] ?? 'other',
      notes: json['notes'] ?? '',
      photoData: json['photoData'] ?? '',
      importanceLevel: json['importanceLevel'] ?? 3,
      lastSeen: json['lastSeen'] != null ? DateTime.tryParse(json['lastSeen']) : null,
      interactionCount: json['interactionCount'] ?? 0,
      isWarning: json['isWarning'] ?? false,
      isVerified: json['isVerified'] ?? true,
      patientId: json['patientId'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'relationship': relationship,
    'notes': notes,
    'photoData': photoData,
    'importanceLevel': importanceLevel,
    'isWarning': isWarning,
    'isVerified': isVerified,
    'patientId': patientId,
  };

  String get lastSeenLabel {
    if (lastSeen == null) return 'Never met';
    final diff = DateTime.now().difference(lastSeen!);
    if (diff.inMinutes < 5) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hr ago';
    if (diff.inDays == 1) return 'Yesterday';
    return '${diff.inDays} days ago';
  }

  String get relationshipLabel {
    return relationship[0].toUpperCase() + relationship.substring(1);
  }
}
