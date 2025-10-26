// lib/models/attendance_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceRecord {
  final String id;
  final String userId;
  final DateTime date;
  final Timestamp? checkIn;
  final Timestamp? checkOut;
  final double? latitude;
  final double? longitude;
  final String status; // 'Present' or 'Absent' (we'll default to Present when marked)
  final Timestamp createdAt;

  AttendanceRecord({
    required this.id,
    required this.userId,
    required this.date,
    this.checkIn,
    this.checkOut,
    this.latitude,
    this.longitude,
    required this.status,
    required this.createdAt,
  });

  factory AttendanceRecord.fromDoc(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return AttendanceRecord(
      id: doc.id,
      userId: data['user_id'],
      date: (data['date'] as Timestamp).toDate(),
      checkIn: data['check_in'],
      checkOut: data['check_out'],
      latitude: data['latitude']?.toDouble(),
      longitude: data['longitude']?.toDouble(),
      status: data['status'] ?? 'Present',
      createdAt: data['created_at'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'user_id': userId,
        'date': Timestamp.fromDate(date),
        'check_in': checkIn,
        'check_out': checkOut,
        'latitude': latitude,
        'longitude': longitude,
        'status': status,
        'created_at': createdAt,
      };
}
