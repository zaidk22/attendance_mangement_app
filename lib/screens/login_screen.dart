// lib/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import 'dashboard_screen.dart';

class LoginScreen extends StatelessWidget {
  final AuthController auth = Get.put(AuthController());
  final TextEditingController emailCtl = TextEditingController();
  final TextEditingController passCtl = TextEditingController();
  final TextEditingController nameCtl = TextEditingController();
  final RxString role = 'student'.obs;

  LoginScreen({Key? key}) : super(key: key);

  void _login() async {
    final err = await auth.signIn(emailCtl.text.trim(), passCtl.text.trim());
    if (err != null) {
      Get.snackbar('Error', err, snackPosition: SnackPosition.BOTTOM);
    } else {
      Get.offAll(() => DashboardScreen());
    }
  }

  void _register() async {
    final name = nameCtl.text.trim();
    final r = role.value;
    final err = await auth.register(name, emailCtl.text.trim(), passCtl.text.trim(), r);
    if (err != null) {
      Get.snackbar('Error', err, snackPosition: SnackPosition.BOTTOM);
    } else {
      Get.offAll(() => DashboardScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Student Attendance System')),
      body: Center(
        child: Container(
          constraints: BoxConstraints(maxWidth: 700),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtl, decoration: const InputDecoration(labelText: 'Name (for register)')),
              const SizedBox(height: 8),
              TextField(controller: emailCtl, decoration: const InputDecoration(labelText: 'Email')),
              const SizedBox(height: 8),
              TextField(controller: passCtl, obscureText: true, decoration: const InputDecoration(labelText: 'Password')),
              const SizedBox(height: 8),
              Obx(() => Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Role:'),
                      Radio<String>(
                        value: 'student',
                        groupValue: role.value,
                        onChanged: (v) => role.value = v ?? 'student',
                      ),
                      const Text('Student'),
                      Radio<String>(
                        value: 'teacher',
                        groupValue: role.value,
                        onChanged: (v) => role.value = v ?? 'teacher',
                      ),
                      const Text('Teacher'),
                    ],
                  )),
              const SizedBox(height: 16),
              Obx(() => auth.loading.value
                  ? const CircularProgressIndicator()
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton(onPressed: _login, child: const Text('Login')),
                        ElevatedButton(onPressed: _register, child: const Text('Register')),
                      ],
                    )),
            ],
          ),
        ),
      ),
    );
  }
}
