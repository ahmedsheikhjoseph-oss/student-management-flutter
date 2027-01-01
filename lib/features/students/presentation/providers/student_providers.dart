import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/student_repository_impl.dart';
import '../../domain/entities/student_entity.dart';
import '../../domain/repositories/student_repository.dart';

// توفير نسخة Firestore
final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

// توفير الـ Repository (حقن التبعيات - Dependency Injection)
final studentRepositoryProvider = Provider<StudentRepository>((ref) {
  return StudentRepositoryImpl(ref.watch(firestoreProvider));
});

// بث مباشر لقائمة الطلاب (Real-time Stream)
final studentsStreamProvider = StreamProvider<List<StudentEntity>>((ref) {
  return ref.watch(studentRepositoryProvider).watchStudents();
});
