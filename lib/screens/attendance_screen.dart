// lib/screens/attendance_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../controllers/attendance_controller.dart';

class AttendanceScreen extends StatelessWidget {
  final AuthController auth = Get.find<AuthController>();
  final AttendanceController ac = Get.put(AttendanceController());

  AttendanceScreen({Key? key}) : super(key: key);

  void _checkIn() async {
    final uid = auth.firebaseUser.value?.uid;
    if (uid == null) return;
    try {
      await ac.markCheckIn(uid);
      Get.snackbar('Success', 'Check-In marked');
    } catch (e) {
      Get.snackbar('Error', e.toString());
    }
  }

  void _checkOut() async {
    final uid = auth.firebaseUser.value?.uid;
    if (uid == null) return;
    try {
      await ac.markCheckOut(uid);
      Get.snackbar('Success', 'Check-Out marked');
    } catch (e) {
      Get.snackbar('Error', e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = auth.appUser.value;
    return Scaffold(
      appBar: AppBar(title: const Text('Attendance')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('Logged in as: ${user?.name ?? ''} (${user?.role ?? ''})'),
            const SizedBox(height: 16),
            Obx(() => ac.busy.value ? const CircularProgressIndicator() : const SizedBox()),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                    icon: const Icon(Icons.login),
                    label: const Text('Check In'),
                    onPressed: ac.busy.value ? null : _checkIn),
                ElevatedButton.icon(
                    icon: const Icon(Icons.logout),
                    label: const Text('Check Out'),
                    onPressed: ac.busy.value ? null : _checkOut),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: StreamBuilder(
                stream: ac.attendanceStream(auth.firebaseUser.value?.uid ?? ''),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Text('No records');
                  final list = snapshot.data as List;
                  return ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (context, i) {
                      final r = list[i];
                      return ListTile(
                        title: Text('${r.date.toLocal().toIso8601String().split('T').first}'),
                        subtitle: Text('In: ${r.checkIn?.toDate() ?? '-'}  Out: ${r.checkOut?.toDate() ?? '-'}'),
                      );
                    },
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
