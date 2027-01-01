import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/student_entity.dart';
import '../providers/student_providers.dart';
import '../widgets/student_card.dart';
import '../widgets/student_form_sheet.dart';

class StudentsPage extends ConsumerStatefulWidget {
  const StudentsPage({super.key});

  @override
  ConsumerState<StudentsPage> createState() => _StudentsPageState();
}

class _StudentsPageState extends ConsumerState<StudentsPage> {
  String _searchQuery = '';

  void _openFormSheet([StudentEntity? student]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => StudentFormSheet(student: student),
    );
  }

  Future<void> _confirmDelete(StudentEntity student) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل أنت متأكد من حذف الطالب "${student.fullName}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style:
                ElevatedButton.styleFrom(backgroundColor: AppTheme.errorColor),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(studentRepositoryProvider).deleteStudent(student.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم حذف الطالب بنجاح'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final studentsAsync = ref.watch(studentsStreamProvider);
    final syncStudents = studentsAsync.valueOrNull ?? const <StudentEntity>[];
    final hasPendingWrites =
        syncStudents.any((student) => student.hasPendingWrites);
    final hasCachedStudents =
        syncStudents.any((student) => student.isFromCache);
    final showSyncStatus = hasPendingWrites || hasCachedStudents;

    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة الطلاب'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openFormSheet(),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Iconsax.user_add),
        label: const Text('إضافة طالب'),
      ),
      body: Column(
        children: [
          // شريط البحث
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              onChanged: (value) =>
                  setState(() => _searchQuery = value.trim().toLowerCase()),
              decoration: const InputDecoration(
                hintText: 'ابحث بالاسم أو الرقم الأكاديمي...',
                prefixIcon: Icon(Iconsax.search_normal),
              ),
            ),
          ),
          if (showSyncStatus)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: hasPendingWrites
                    ? Colors.orange.withValues(alpha: 0.12)
                    : AppTheme.primaryColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    hasPendingWrites ? Iconsax.refresh : Iconsax.cloud,
                    size: 17,
                    color: hasPendingWrites
                        ? Colors.deepOrange
                        : AppTheme.primaryColor,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      [
                        if (hasPendingWrites) 'تغييرات بانتظار المزامنة',
                        if (hasCachedStudents) 'تعرض بيانات محفوظة محلياً',
                      ].join(' • '),
                      style: TextStyle(
                        fontSize: 12,
                        color: hasPendingWrites
                            ? Colors.deepOrange
                            : AppTheme.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          // قائمة الطلاب
          Expanded(
            child: studentsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Iconsax.warning_2,
                          size: 48, color: AppTheme.errorColor),
                      const SizedBox(height: 12),
                      Text('تعذر تحميل البيانات: $error',
                          textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => ref.invalidate(studentsStreamProvider),
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (students) {
                final filtered = students.where((s) {
                  if (_searchQuery.isEmpty) return true;
                  return s.fullName.toLowerCase().contains(_searchQuery) ||
                      s.academicNumber.toLowerCase().contains(_searchQuery);
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Iconsax.people,
                            size: 64, color: Colors.grey.shade400),
                        const SizedBox(height: 12),
                        Text(
                          _searchQuery.isEmpty
                              ? 'لا يوجد طلاب حالياً'
                              : 'لا توجد نتائج مطابقة للبحث',
                          style: const TextStyle(
                              fontSize: 16, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final student = filtered[index];
                    return StudentCard(
                      student: student,
                      onEdit: () => _openFormSheet(student),
                      onDelete: () => _confirmDelete(student),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
