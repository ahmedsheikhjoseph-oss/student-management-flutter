import '../entities/student_entity.dart';

abstract class StudentRepository {
  Stream<List<StudentEntity>> watchStudents();
  Future<void> addStudent(StudentEntity student);
  Future<void> updateStudent(StudentEntity student);
  Future<void> deleteStudent(String id);
}
