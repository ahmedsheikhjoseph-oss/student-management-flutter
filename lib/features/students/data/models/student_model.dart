import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/student_entity.dart';

class StudentModel extends StudentEntity {
  const StudentModel({
    required super.id,
    required super.fullName,
    required super.academicNumber,
    required super.grade,
    required super.phone,
    required super.createdAt,
    super.hasPendingWrites = false,
    super.isFromCache = false,
  });

  factory StudentModel.fromEntity(StudentEntity entity) {
    return StudentModel(
      id: entity.id,
      fullName: entity.fullName,
      academicNumber: entity.academicNumber,
      grade: entity.grade,
      phone: entity.phone,
      createdAt: entity.createdAt,
      hasPendingWrites: entity.hasPendingWrites,
      isFromCache: entity.isFromCache,
    );
  }

  StudentEntity toEntity() {
    return StudentEntity(
      id: id,
      fullName: fullName,
      academicNumber: academicNumber,
      grade: grade,
      phone: phone,
      createdAt: createdAt,
      hasPendingWrites: hasPendingWrites,
      isFromCache: isFromCache,
    );
  }

  factory StudentModel.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snapshot, {
    bool isFromCache = false,
  }) {
    final data = snapshot.data() ?? const <String, dynamic>{};
    return StudentModel(
      id: snapshot.id,
      fullName: data['fullName'] ?? '',
      academicNumber: data['academicNumber'] ?? '',
      grade: data['grade'] ?? '',
      phone: data['phone'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      hasPendingWrites: snapshot.metadata.hasPendingWrites,
      isFromCache: isFromCache || snapshot.metadata.isFromCache,
    );
  }

  factory StudentModel.fromFirestore(DocumentSnapshot doc) {
    return StudentModel.fromSnapshot(
      doc as DocumentSnapshot<Map<String, dynamic>>,
    );
  }

  Map<String, dynamic> toFirestore({DateTime? updatedAt}) {
    return {
      'fullName': fullName,
      'academicNumber': academicNumber,
      'grade': grade,
      'phone': phone,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt ?? DateTime.now()),
    };
  }
}
