Student Attendance System (Full)
--------------------------------
This project skeleton implements the Student Attendance System matching the report.
Key points:
- Firestore collections and fields match the report schema:
  - students: { student_id, name, email, department, roll_no, phone, created_at }
  - attendance: { attendance_id, student_id, date, check_in, check_out, latitude, longitude, status, remarks, created_at }
- Implemented features (skeleton + ready to run after adding Firebase config):
  - Anonymous / Email auth (Firebase)
  - Check-In / Check-Out with GPS capture (Geolocator)
  - Attendance history listing
  - Report generation placeholder (PDF export)
Setup:
1. Add firebase config (android/app/google-services.json, ios/Runner/GoogleService-Info.plist)
2. flutter pub get
3. flutter run
# attendance_mangement_app
