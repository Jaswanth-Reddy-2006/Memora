class PatientProfileModel {
  final String? id;
  final String patientId;
  final String dailyRoutine;
  final List<String> medicalConditions;
  final List<MedicationEntry> medicationSchedule;
  final String behaviorPatterns;
  final List<String> importantPeople;
  final String specialNotes;
  
  // Phase 5
  final List<String> habits;
  final List<String> moodTriggers;
  final String assistantStyle;
  final Map<String, dynamic> dailyGoals;


  PatientProfileModel({
    this.id,
    required this.patientId,
    this.dailyRoutine = '',
    this.medicalConditions = const [],
    this.medicationSchedule = const [],
    this.behaviorPatterns = '',
    this.importantPeople = const [],
    this.specialNotes = '',
    this.habits = const [],
    this.moodTriggers = const [],
    this.assistantStyle = 'comforting',
    this.dailyGoals = const {'steps': 0, 'water': 0, 'medsCompleted': 0, 'totalMeds': 0},
  });

  factory PatientProfileModel.fromJson(Map<String, dynamic> json) {
    return PatientProfileModel(
      id: json['_id'],
      patientId: json['patientId'] ?? '',
      dailyRoutine: json['dailyRoutine'] ?? '',
      medicalConditions: List<String>.from(json['medicalConditions'] ?? []),
      medicationSchedule: (json['medicationSchedule'] as List?)
          ?.map((m) => MedicationEntry.fromJson(m))
          .toList() ?? [],
      behaviorPatterns: json['behaviorPatterns'] ?? '',
      importantPeople: List<String>.from(json['importantPeople'] ?? []),
      specialNotes: json['specialNotes'] ?? '',
      habits: List<String>.from(json['habits'] ?? []),
      moodTriggers: List<String>.from(json['moodTriggers'] ?? []),
      assistantStyle: json['assistantStyle'] ?? 'comforting',
      dailyGoals: Map<String, dynamic>.from(json['dailyGoals'] ?? {'steps': 0, 'water': 0, 'medsCompleted': 0, 'totalMeds': 0}),
    );
  }

  Map<String, dynamic> toJson() => {
    'patientId': patientId,
    'dailyRoutine': dailyRoutine,
    'medicalConditions': medicalConditions,
    'medicationSchedule': medicationSchedule.map((m) => m.toJson()).toList(),
    'behaviorPatterns': behaviorPatterns,
    'importantPeople': importantPeople,
    'specialNotes': specialNotes,
    'habits': habits,
    'moodTriggers': moodTriggers,
    'assistantStyle': assistantStyle,
    'dailyGoals': dailyGoals,
  };
}

class MedicationEntry {
  final String name;
  final String dosage;
  final String time;
  final String frequency;

  MedicationEntry({
    required this.name,
    this.dosage = '',
    this.time = '',
    this.frequency = 'daily',
  });

  factory MedicationEntry.fromJson(Map<String, dynamic> json) {
    return MedicationEntry(
      name: json['name'] ?? '',
      dosage: json['dosage'] ?? '',
      time: json['time'] ?? '',
      frequency: json['frequency'] ?? 'daily',
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'dosage': dosage,
    'time': time,
    'frequency': frequency,
  };
}
