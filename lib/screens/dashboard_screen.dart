// lib/screens/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import 'attendance_screen.dart';
import 'report_screen.dart';

class DashboardScreen extends StatelessWidget {
  final AuthController auth = Get.find<AuthController>();

  DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final user = auth.appUser.value;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(onPressed: () => auth.signOut(), icon: const Icon(Icons.logout)),
        ],
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1000),
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text('Welcome, ${user?.name ?? 'User'}', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 20),
              Wrap(
                spacing: 20,
                runSpacing: 12,
                children: [
                  ElevatedButton.icon(
                    icon: const Icon(Icons.how_to_reg),
                    label: const Text('Mark Attendance'),
                    onPressed: () => Get.to(() => AttendanceScreen()),
                  ),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.pie_chart),
                    label: const Text('View Attendance Graph'),
                    onPressed: () => Get.to(() => ReportScreen()),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
  child: Obx(() {
    final user = auth.appUser.value;
    if (user == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Center(
      child: Text(
        'Role: ${user.role}',
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }),
)

              // Expanded(
              //   child: StreamBuilder(
              //     stream: auth.firebaseUser.stream,
              //     builder: (context, snapshot) {
              //       // simple placeholder: show auth info
              //       return Center(child: Text('Role: ${auth.appUser.value?.role ?? '—'}'));
              //     },
              //   ),
              // )
            ],
          ),
        ),
      ),
    );
  }
}
