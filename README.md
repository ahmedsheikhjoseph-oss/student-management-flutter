# Student Management App (Flutter + Firebase)

تطبيق إدارة الطلاب باستخدام **Flutter** و **Firebase** مع تطبيق **Clean Architecture** (فصل المسؤوليات) وإدارة الحالة عبر **Riverpod**.

## هيكلية المشروع
- `lib/core/theme/app_theme.dart`: الهوية البصرية ونظام الألوان وخط Cairo.
- `lib/features/students/domain/`: طبقة العمل النقية (`StudentEntity`, `StudentRepository`).
- `lib/features/students/data/`: طبقة البيانات والتعامل مع Firestore (`StudentModel`, `StudentRepositoryImpl`).
- `lib/features/students/presentation/providers/`: مزودات الحالة (`Riverpod Providers`).

## خطوات التشغيل
1. فك الضغط وضع الملفات داخل مشروع Flutter الخاص بك (أو نفّذ `flutter create .` داخل المجلد).
2. نفّذ الأمر `flutter pub get` لتحميل الحزم.
3. شغل التطبيق بتنفيذ الامر `flutter run`
  
4. ويمكنك ربط المشروع بـ Firebase باستخدام: 
   ```bash
   firebase login
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
