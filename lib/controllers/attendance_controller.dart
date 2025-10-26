// lib/controllers/attendance_controller.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import '../models/attendance_model.dart';
import '../services/firestore_service.dart';

class AttendanceController extends GetxController {
  final FirestoreService _fs = FirestoreService();

  final RxList<AttendanceRecord> records = <AttendanceRecord>[].obs;
  final RxBool busy = false.obs;

  Stream<List<AttendanceRecord>> attendanceStream(String userId) {
    return _fs.attendanceStreamForUser(userId);
  }

  Future<Position> _determinePosition() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied');
    }
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permission denied');
      }
    }
    return await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }

  Future<void> markCheckIn(String userId) async {
    busy.value = true;
    try {
      final pos = await _determinePosition();
      final now = DateTime.now();
      await _fs.addAttendance(
        userId: userId,
        date: DateTime(now.year, now.month, now.day),
        checkIn: Timestamp.fromDate(now),
        latitude: pos.latitude,
        longitude: pos.longitude,
      );
    } finally {
      busy.value = false;
    }
  }

  Future<void> markCheckOut(String userId) async {
    busy.value = true;
    try {
      // We will update the existing doc for the day
      final now = DateTime.now();
      final id = '${userId}_${DateTime(now.year, now.month, now.day).toIso8601String().split('T').first}';
      final docRef = FirebaseFirestore.instance.collection('attendance').doc(id);
      final pos = await _determinePosition();
      await docRef.set({
        'check_out': Timestamp.fromDate(now),
        'latitude': pos.latitude,
        'longitude': pos.longitude,
      }, SetOptions(merge: true));
    } finally {
      busy.value = false;
    }
  }

  Future<Map<String, int>> attendanceSummary(String userId, int year, int month) async {
    final list = await _fs.getAttendanceForMonth(userId, year, month);
    int present = list.length;
    final daysInMonth = DateTime(year, month + 1, 0).day;
    int absent = daysInMonth - present;
    return {'present': present, 'absent': absent};
  }
}
