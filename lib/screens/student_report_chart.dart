// student_report_chart.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class StudentReportChart extends StatelessWidget {
  // Sample data — replace with real attendance data later
  final List<BarChartGroupData> data = [
    BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 22, color: Colors.blue)]), // Present
    BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 5, color: Colors.red)]), // Absent
  ];

  @override
  Widget build(BuildContext context) {
    return BarChart(
      BarChartData(
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, getTitlesWidget: (value, _) {
              switch (value.toInt()) {
                case 0:
                  return Text('Present');
                case 1:
                  return Text('Absent');
                default:
                  return Text('');
              }
            }),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true),
          ),
        ),
        borderData: FlBorderData(show: false),
        barGroups: data,
      ),
    );
  }
}
