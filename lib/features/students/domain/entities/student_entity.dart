class StudentEntity {
  final String id;
  final String fullName;
  final String academicNumber;
  final String grade;
  final String phone;
  final DateTime createdAt;
  final bool hasPendingWrites;
  final bool isFromCache;

  const StudentEntity({
    required this.id,
    required this.fullName,
    required this.academicNumber,
    required this.grade,
    required this.phone,
    required this.createdAt,
    this.hasPendingWrites = false,
    this.isFromCache = false,
  });

  StudentEntity copyWith({
    String? id,
    String? fullName,
    String? academicNumber,
    String? grade,
    String? phone,
    DateTime? createdAt,
    bool? hasPendingWrites,
    bool? isFromCache,
  }) {
    return StudentEntity(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      academicNumber: academicNumber ?? this.academicNumber,
      grade: grade ?? this.grade,
      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
      hasPendingWrites: hasPendingWrites ?? this.hasPendingWrites,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }
}
