class Group {
  final String id;
  final String name;
  final String course;
  final int members;
  final String description;
  final bool joined;
  final String? createdBy;
  final DateTime? createdAt;

  const Group({
    required this.id,
    required this.name,
    required this.course,
    required this.members,
    required this.description,
    required this.joined,
    this.createdBy,
    this.createdAt,
  });

  factory Group.fromMap(Map<String, dynamic> map) {
    return Group(
      id: (map['id'] ?? '').toString(),
      name: map['name'] as String? ?? '',
      course: map['course'] as String? ?? '',
      members: map['members'] as int? ?? 0,
      description: map['description'] as String? ?? '',
      joined: map['joined'] as bool? ?? false,
      createdBy: map['createdBy'] as String?,
      createdAt: map['createdAt'] is String 
        ? DateTime.parse(map['createdAt'] as String)
        : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'course': course,
      'members': members,
      'description': description,
      'joined': joined,
      'createdBy': createdBy,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  Group copyWith({
    String? id,
    String? name,
    String? course,
    int? members,
    String? description,
    bool? joined,
    String? createdBy,
    DateTime? createdAt,
  }) {
    return Group(
      id: id ?? this.id,
      name: name ?? this.name,
      course: course ?? this.course,
      members: members ?? this.members,
      description: description ?? this.description,
      joined: joined ?? this.joined,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
