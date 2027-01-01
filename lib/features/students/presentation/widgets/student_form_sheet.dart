import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import '../../domain/entities/student_entity.dart';
import '../providers/student_providers.dart';

class StudentFormSheet extends ConsumerStatefulWidget {
  final StudentEntity? student; // null للإضافة، وقيمة للتعديل

  const StudentFormSheet({super.key, this.student});

  @override
  ConsumerState<StudentFormSheet> createState() => _StudentFormSheetState();
}

class _StudentFormSheetState extends ConsumerState<StudentFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _academicNoController;
  late final TextEditingController _gradeController;
  late final TextEditingController _phoneController;
  bool _isSaving = false;

  bool get _isEditing => widget.student != null;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.student?.fullName ?? '');
    _academicNoController =
        TextEditingController(text: widget.student?.academicNumber ?? '');
    _gradeController = TextEditingController(text: widget.student?.grade ?? '');
    _phoneController = TextEditingController(text: widget.student?.phone ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _academicNoController.dispose();
    _gradeController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final repo = ref.read(studentRepositoryProvider);
      final entity = StudentEntity(
        id: widget.student?.id ?? '',
        fullName: _nameController.text.trim(),
        academicNumber: _academicNoController.text.trim(),
        grade: _gradeController.text.trim(),
        phone: _phoneController.text.trim(),
        createdAt: widget.student?.createdAt ?? DateTime.now(),
      );

      if (_isEditing) {
        await repo.updateStudent(entity);
      } else {
        await repo.addStudent(entity);
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing
                ? 'تم تسجيل التعديلات وستتم مزامنتها تلقائياً'
                : 'تم تسجيل الإضافة وستتم مزامنتها تلقائياً'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ أثناء الحفظ: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // مقبض السحب العلوي
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _isEditing ? 'تعديل بيانات الطالب' : 'إضافة طالب جديد',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'الاسم الكامل',
                  prefixIcon: Icon(Iconsax.user),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'يرجى إدخال اسم الطالب'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _academicNoController,
                decoration: const InputDecoration(
                  labelText: 'الرقم الأكاديمي',
                  prefixIcon: Icon(Iconsax.personalcard),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'يرجى إدخال الرقم الأكاديمي'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _gradeController,
                decoration: const InputDecoration(
                  labelText: 'الصف / المستوى',
                  prefixIcon: Icon(Iconsax.teacher),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'يرجى إدخال الصف أو المستوى'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'رقم الهاتف',
                  prefixIcon: Icon(Iconsax.call),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'يرجى إدخال رقم الهاتف'
                    : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isSaving ? null : _submit,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : Text(_isEditing ? 'حفظ التعديلات' : 'إضافة الطالب'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
