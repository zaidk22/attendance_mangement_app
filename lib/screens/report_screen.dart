import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import '../controllers/auth_controller.dart';
import '../controllers/attendance_controller.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({Key? key}) : super(key: key);

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final AuthController auth = Get.find<AuthController>();
  final AttendanceController ac = Get.find<AttendanceController>();
  DateTime selected = DateTime.now();
  int present = 0;
  int absent = 0;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    final uid = auth.firebaseUser.value?.uid;
    if (uid == null) return;
    setState(() => loading = true);
    final map = await ac.attendanceSummary(uid, selected.year, selected.month);
    setState(() {
      present = map['present'] ?? 0;
      absent = map['absent'] ?? 0;
      loading = false;
    });
  }

  void _pickMonth() async {
    final picked = await showMonthPicker();
    if (picked != null) {
      setState(() => selected = picked);
      await _loadSummary();
    }
  }

  Future<DateTime?> showMonthPicker() async {
    final now = DateTime.now();
    DateTime? picked;
    await showDialog(
      context: context,
      builder: (ctx) {
        int selYear = selected.year;
        int selMonth = selected.month;
        return AlertDialog(
          title: const Text('Select Month'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButton<int>(
                value: selMonth,
                items: List.generate(12, (i) => i + 1)
                    .map((m) => DropdownMenuItem(
                        value: m,
                        child: Text(DateFormat.MMMM().format(DateTime(0, m)))))
                    .toList(),
                onChanged: (v) => selMonth = v ?? selMonth,
              ),
              const SizedBox(height: 10),
              DropdownButton<int>(
                value: selYear,
                items: List.generate(5, (i) => now.year - i)
                    .map((y) => DropdownMenuItem(
                        value: y, child: Text('$y')))
                    .toList(),
                onChanged: (v) => selYear = v ?? selYear,
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            TextButton(
              onPressed: () {
                picked = DateTime(selYear, selMonth, 1);
                Navigator.pop(ctx);
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
    return picked;
  }

 Future<void> _generateAndOpenPDF() async {
  try {
    final pdf = pw.Document();

    final total = present + absent;
    final presentPct = total == 0 ? 0.0 : (present / total * 100);
    final absentPct = total == 0 ? 0.0 : (absent / total * 100);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(24),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Center(
                  child: pw.Text(
                    "Student Attendance Report",
                    style: pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Divider(),
                pw.SizedBox(height: 10),
                pw.Text("Name: ${auth.firebaseUser.value?.email ?? 'N/A'}"),
                pw.Text("Month: ${DateFormat.yMMMM().format(selected)}"),
                pw.SizedBox(height: 20),
                pw.Text("Summary:",
                    style: pw.TextStyle(
                        fontSize: 18, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 10),
                pw.Table(
                  border: pw.TableBorder.all(),
                  children: [
                    pw.TableRow(
                      decoration:
                          const pw.BoxDecoration(color: PdfColors.grey300),
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text('Status',
                              style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold)),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text('Count',
                              style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold)),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text('Percentage',
                              style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold)),
                        ),
                      ],
                    ),
                    pw.TableRow(children: [
                      pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text('Present')),
                      pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text('$present')),
                      pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text('${presentPct.toStringAsFixed(2)}%')),
                    ]),
                    pw.TableRow(children: [
                      pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text('Absent')),
                      pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text('$absent')),
                      pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Text('${absentPct.toStringAsFixed(2)}%')),
                    ]),
                  ],
                ),
                pw.SizedBox(height: 20),
                pw.Center(
                  child: pw.Text(
                    "Generated on: ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now())}",
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    final bytes = await pdf.save();
    final dir = await getTemporaryDirectory(); // ✅ temporary directory
    final file = File(
        "${dir.path}/attendance_report_${DateFormat('yyyy_MM').format(selected)}.pdf");
    await file.writeAsBytes(bytes);

    await OpenFilex.open(file.path);
  } catch (e) {
    debugPrint("PDF generation error: $e");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to generate PDF: $e')),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    final total = present + absent;

    return Scaffold(
      appBar: AppBar(title: const Text('Attendance Graph (Pie)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('Month: ${DateFormat.yMMMM().format(selected)}'),
            const SizedBox(height: 8),
            ElevatedButton(onPressed: _pickMonth, child: const Text('Change Month')),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _generateAndOpenPDF,
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text('Download PDF'),
            ),
            const SizedBox(height: 24),
            if (loading) const CircularProgressIndicator(),
            if (!loading)
              Expanded(
                child: Center(
                  child: SizedBox(
                    width: 350,
                    height: 350,
                    child: PieChart(
                      PieChartData(
                        sections: [
                          PieChartSectionData(
                            value: present.toDouble(),
                            title: 'Present\n$present',
                            color: Colors.green,
                            radius: 110,
                            titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                          PieChartSectionData(
                            value: absent.toDouble(),
                            title: 'Absent\n$absent',
                            color: Colors.red,
                            radius: 100,
                            titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            if (!loading) Text('Present: $present   Absent: $absent'),
          ],
        ),
      ),
    );
  }
}
