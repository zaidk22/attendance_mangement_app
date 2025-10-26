import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:student_attendance_full/screens/splash_screen.dart';
import 'controllers/auth_controller.dart';
import 'controllers/attendance_controller.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/attendance_screen.dart';
import 'package:firebase_core/firebase_core.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

     await Firebase.initializeApp(

      name: "Attendance",
  options: const FirebaseOptions(
    apiKey: "AIzaSyBym9Zgf-G1o38C4DkysicI_CBRUDkvu6s",
    appId: "1:502375839339:android:e45cee2f11cd81018b232e",
    messagingSenderId: "502375839339",
    projectId: "attendance-manager-279aa",
    storageBucket: "attendance-manager-279aa.appspot.com",

  ),
);


  Get.put(AuthController());
  Get.put(AttendanceController(),);
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Attendance System',
      initialRoute: '/',
      getPages: [
        GetPage(name: '/', page: () => SplashScreen()),
         GetPage(name: '/login', page: () => LoginScreen()),
        GetPage(name: '/dashboard', page: () => DashboardScreen()),
        GetPage(name: '/attendance', page: () => AttendanceScreen()),
    
      ],
    );
  }
}
