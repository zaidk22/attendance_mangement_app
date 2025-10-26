// lib/services/firestore_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/attendance_model.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> createUserIfNotExists(AppUser user) async {
    final docRef = _db.collection(STUDENTS_COLLECTION).doc(user.uid);
    final doc = await docRef.get();
    if (!doc.exists) {
      await docRef.set(user.toMap());
    }
  }

  Future<void> addAttendance({
    required String userId,
    required DateTime date,
    Timestamp? checkIn,
    Timestamp? checkOut,
    double? latitude,
    double? longitude,
  }) async {
    final id = '${userId}_${date.toIso8601String().split('T').first}';
    final docRef = _db.collection(ATTENDANCE_COLLECTION).doc(id);
    final data = {
      'user_id': userId,
      'date': Timestamp.fromDate(date),
      'check_in': checkIn,
      'check_out': checkOut,
      'latitude': latitude,
      'longitude': longitude,
      'status': 'Present',
      'created_at': Timestamp.now()
    };

    await docRef.set(data, SetOptions(merge: true));
  }

Stream<List<AttendanceRecord>> attendanceStreamForUser(String userId) {
  return _db
      .collection(ATTENDANCE_COLLECTION)
      .where('user_id', isEqualTo: userId)
      .snapshots()
      .map((snap) {
        final list = snap.docs.map((d) => AttendanceRecord.fromDoc(d)).toList();
        list.sort((a, b) => b.date.compareTo(a.date)); // sort locally
        return list;
      });
}



Future<List<AttendanceRecord>> getAttendanceForMonth(String userId, int year, int month) async {
  final start = DateTime(year, month, 1);
  final end = DateTime(year, month + 1, 1).subtract(const Duration(milliseconds: 1));

  final snap = await _db
      .collection(ATTENDANCE_COLLECTION)
      .where('user_id', isEqualTo: userId)
      .orderBy('date')
      .get(); // no composite index needed if you filter in Dart

  return snap.docs
      .map((d) => AttendanceRecord.fromDoc(d))
      .where((rec) =>
          rec.date.isAfter(start.subtract(const Duration(seconds: 1))) &&
          rec.date.isBefore(end.add(const Duration(seconds: 1))))
      .toList();
}
}
