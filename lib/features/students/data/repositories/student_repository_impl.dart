import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../../domain/entities/student_entity.dart';
import '../../domain/repositories/student_repository.dart';
import '../models/student_model.dart';

class StudentRepositoryImpl implements StudentRepository {
  final FirebaseFirestore _firestore;
  StudentRepositoryImpl(this._firestore);

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('students');

  @override
  Stream<List<StudentEntity>> watchStudents() {
    return _collection
        .orderBy('createdAt', descending: true)
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) => snapshot.docs
            .map((doc) => StudentModel.fromSnapshot(
                  doc,
                  isFromCache: snapshot.metadata.isFromCache,
                ).toEntity())
            .toList());
  }

  @override
  Future<void> addStudent(StudentEntity student) async {
    final document =
        student.id.isEmpty ? _collection.doc() : _collection.doc(student.id);
    final model = StudentModel.fromEntity(student.copyWith(id: document.id));
    _queueWrite(document.set(model.toFirestore()));
  }

  @override
  Future<void> updateStudent(StudentEntity student) async {
    final model = StudentModel.fromEntity(student);
    _queueWrite(_collection.doc(student.id).set(
          model.toFirestore(),
          SetOptions(merge: true),
        ));
  }

  @override
  Future<void> deleteStudent(String id) async {
    _queueWrite(_collection.doc(id).delete());
  }

  // Firestore applies writes to its local cache immediately; awaiting the write
  // future would keep the UI open until the server acknowledges it.
  void _queueWrite(Future<void> write) {
    unawaited(write.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('Firestore write failed: $error');
      },
    ));
  }
}
