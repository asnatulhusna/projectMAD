// home_page.dart
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Widget buildPieChart(String title, double percent, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 150,
          width: 150,
          child: PieChart(
            PieChartData(
              sections: [
                PieChartSectionData(
                  value: percent,
                  color: color,
                  radius: 50,
                  title: '${percent.toStringAsFixed(1)}%',
                  titleStyle: const TextStyle(fontWeight: FontWeight.bold),
                ),
                PieChartSectionData(
                  value: 100 - percent,
                  color: Colors.grey.shade300,
                  radius: 50,
                )
              ],
              sectionsSpace: 0,
              centerSpaceRadius: 30,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Dashboard Overview', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              buildPieChart('Parent Registered', 72, Colors.blue),
              buildPieChart('Activity Joined', 56, Colors.orange),
              buildPieChart('Review Rate', 84, Colors.green),
            ],
          ),
          const SizedBox(height: 40),
          const Text('Most Common Review:', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                '"Great platform! My child really enjoys the lessons and the activities are engaging."',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          )
        ],
      ),
    );
  }
}
