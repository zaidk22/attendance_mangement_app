class Student {
  String studentId;
  String name;
  String email;
  String department;
  String rollNo;
  String phone;
  Student({required this.studentId, required this.name, required this.email, required this.department, required this.rollNo, required this.phone});

  Map<String, dynamic> toJson() => {
    'student_id': studentId,
    'name': name,
    'email': email,
    'department': department,
    'roll_no': rollNo,
    'phone': phone
  };

  static Student fromJson(Map<String, dynamic> j) => Student(
    studentId: j['student_id'] ?? '',
    name: j['name'] ?? '',
    email: j['email'] ?? '',
    department: j['department'] ?? '',
    rollNo: j['roll_no'] ?? '',
    phone: j['phone'] ?? '',
  );
}
