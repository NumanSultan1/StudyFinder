class Student {
  final String id;
  final String name;
  final String course;
  final String emoji;
  final bool online;

  const Student({
    required this.id,
    required this.name,
    required this.course,
    required this.emoji,
    required this.online,
  });

  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: (map['id'] ?? '').toString(),
      name: map['name'] as String? ?? '',
      course: map['course'] as String? ?? '',
      emoji: map['emoji'] as String? ?? '👨‍🎓',
      online: map['online'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'course': course,
      'emoji': emoji,
      'online': online,
    };
  }

  Student copyWith({
    String? id,
    String? name,
    String? course,
    String? emoji,
    bool? online,
  }) {
    return Student(
      id: id ?? this.id,
      name: name ?? this.name,
      course: course ?? this.course,
      emoji: emoji ?? this.emoji,
      online: online ?? this.online,
    );
  }
}
