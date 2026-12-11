# Student Record Hub — Complete Setup, Supabase SQL & Chrome/APK Guide

## 1. Where to Put Supabase URL & Anon/Publishable Key
You can set your Supabase credentials in **any** of these three places:
1. **`lib/services/cloud_config.dart`** (Recommended in code):
   Set `supabaseUrl` and `supabaseKey` directly inside `CloudConfig`.
2. **In-App Cloud Settings Dialog** (At runtime):
   Click the **Tune icon** (`🎛️`) in the top-right corner of the app, paste your **Project URL** and **Anon / Publishable Key**, and tap **Save & Sync**.
3. **Terminal `--dart-define` flags** when running:
   ```bash
   flutter run -d chrome --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_KEY=YOUR_ANON_OR_PUBLISHABLE_KEY
   ```

## 2. Which Tables to Create in Supabase
Run `supabase_schema.sql` (also located at `database/supabase_tables.sql`) inside **Supabase Dashboard -> SQL Editor**. It creates two tables:
1. **`public.departments`**: `id`, `code`, `name`, `created_at` (pre-seeded with standard university departments).
2. **`public.students`**: `id`, `name`, `roll_number`, `registration_number`, `email`, `phone`, `department`, `department_id`, `semester`, `session_year`, `gender`, `cgpa`, `address`, `is_deleted`, `updated_at`.

## 3. Run in Google Chrome (VS Code Terminal)
1. Extract `student_record_manager_complete.zip` and open `student_record_manager_complete` in **VS Code**.
2. Open the VS Code terminal (`Ctrl + ~`) and run:
   ```bash
   flutter create . --platforms=web,android --org com.university.studentrecords
   flutter pub get
   flutter run -d chrome
   ```

## 4. Build an Android APK Without Android Studio
```bash
flutter build apk --release
```
Output path: `build/app/outputs/flutter-apk/app-release.apk`
