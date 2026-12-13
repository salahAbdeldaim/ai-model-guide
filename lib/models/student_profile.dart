/// The small local profile created during onboarding.
class StudentProfile {
  const StudentProfile({
    required this.name,
    required this.level,
    required this.interest,
  });

  final String name;
  final String level;
  final String interest;

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    return StudentProfile(
      name: (json['name'] ?? '').toString(),
      level: (json['level'] ?? studyLevels.first).toString(),
      interest: (json['interest'] ?? interests.first).toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'name': name,
      'level': level,
      'interest': interest,
    };
  }

  StudentProfile copyWith({String? name, String? level, String? interest}) {
    return StudentProfile(
      name: name ?? this.name,
      level: level ?? this.level,
      interest: interest ?? this.interest,
    );
  }

  static const List<String> studyLevels = <String>[
    'طالب جامعي',
    'طالب دراسات عليا',
    'مهتم بالتعلم الذاتي',
  ];

  static const List<String> interests = <String>[
    'توليد النصوص',
    'الصور والرؤية الحاسوبية',
    'الصوت والكلام',
    'النماذج العربية',
    'الترجمة والتلخيص',
  ];
}
