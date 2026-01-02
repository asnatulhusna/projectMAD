import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;
import 'package:alphakidz/api_helper.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  final List<String> months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  // Initialize with 0.0 to ensure doubles
  List<double> parentRegistrations = List.filled(12, 0.0);
  List<double> childRegistrations = List.filled(12, 0.0);
  bool isLoading = true;

  Map<String, List<double>> categoryAttempts = {
    'alphabet': List.filled(12, 0.0),
    'numbers': List.filled(12, 0.0),
    'colours': List.filled(12, 0.0),
    'shapes': List.filled(12, 0.0),
  };
  bool isLoadingCategory = true;

  // category -> pageType -> list of doubles per month
  Map<String, Map<String, List<double>>> categoryPageTypeData = {
    'alphabet': {
      'activity': List.filled(12, 0.0),
      'lesson': List.filled(12, 0.0),
      'quiz': List.filled(12, 0.0),
    },
    'numbers': {
      'activity': List.filled(12, 0.0),
      'lesson': List.filled(12, 0.0),
      'quiz': List.filled(12, 0.0),
    },
    'colours': {
      'activity': List.filled(12, 0.0),
      'lesson': List.filled(12, 0.0),
      'quiz': List.filled(12, 0.0),
    },
    'shapes': {
      'activity': List.filled(12, 0.0),
      'lesson': List.filled(12, 0.0),
      'quiz': List.filled(12, 0.0),
    },
  };
  bool isLoadingPageType = true;

  @override
  void initState() {
    super.initState();
    fetchReportData();
    fetchCategoryData();
    fetchCategoryPageTypeData();
  }

  Future<void> fetchReportData() async {
    final year = DateTime.now().year.toString();

    try {
      final response = await http.post(
        Uri.parse(ApiHelper.getUrl('getPCreport.php')),
        body: {'year': year},
      );

      debugPrint('Status: ${response.statusCode}');
      debugPrint('Body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        if (jsonData['success'] == true) {
          final parentData = jsonData['parent'] as Map<String, dynamic>;
          final childData = jsonData['child'] as Map<String, dynamic>;

          setState(() {
            parentRegistrations = List.generate(12, (i) {
              final key = (i + 1).toString().padLeft(2, '0');
              return double.tryParse(parentData[key]?.toString() ?? '0') ?? 0.0;
            });

            childRegistrations = List.generate(12, (i) {
              final key = (i + 1).toString().padLeft(2, '0');
              return double.tryParse(childData[key]?.toString() ?? '0') ?? 0.0;
            });

            isLoading = false;
          });
        } else {
          throw Exception(jsonData['message'] ?? 'Invalid server response');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Fetch error: $e');
      setState(() => isLoading = false);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to fetch data: $e')),
        );
      }
    }
  }

  Future<void> fetchCategoryData() async {
    final year = DateTime.now().year.toString();

    try {
      final response = await http.post(
        Uri.parse(ApiHelper.getUrl('categorystatistic.php')),
        body: {'year': year},
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        if (jsonData['success'] == true) {
          final categoryData = jsonData['categoryData'] as Map<String, dynamic>;

          setState(() {
            categoryAttempts['alphabet'] = List.generate(12, (i) {
              final key = (i + 1).toString().padLeft(2, '0');
              return (categoryData['alphabet']?[key] ?? 0).toDouble();
            });
            categoryAttempts['numbers'] = List.generate(12, (i) {
              final key = (i + 1).toString().padLeft(2, '0');
              return (categoryData['numbers']?[key] ?? 0).toDouble();
            });
            categoryAttempts['colours'] = List.generate(12, (i) {
              final key = (i + 1).toString().padLeft(2, '0');
              return (categoryData['colours']?[key] ?? 0).toDouble();
            });
            categoryAttempts['shapes'] = List.generate(12, (i) {
              final key = (i + 1).toString().padLeft(2, '0');
              return (categoryData['shapes']?[key] ?? 0).toDouble();
            });

            isLoadingCategory = false;
          });
        } else {
          throw Exception('API returned failure');
        }
      } else {
        throw Exception('Server error ${response.statusCode}');
      }
    } catch (e) {
      setState(() => isLoadingCategory = false);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to fetch category data: $e')),
        );
      }
    }
  }

  Future<void> fetchCategoryPageTypeData() async {
    final year = DateTime.now().year.toString();

    try {
      final response = await http.post(
        Uri.parse(ApiHelper.getUrl('categorystatistic.php')),
        body: {'year': year},
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        if (jsonData['success'] == true) {
          final pageTypeData = jsonData['pageTypeData'] as Map<String, dynamic>;

          // Convert to Map<String, List<double>>
          Map<String, List<double>> pageTypeMonthly = {};
          pageTypeData.forEach((pageType, monthMap) {
            final m = monthMap as Map<String, dynamic>;
            pageTypeMonthly[pageType] = List.generate(12, (i) {
              final key = (i + 1).toString().padLeft(2, '0');
              return (m[key] ?? 0).toDouble();
            });
          });

          setState(() {
            // Assign each pageType data under a special category key, for example 'all'
            categoryPageTypeData.clear();
            categoryPageTypeData['all'] = pageTypeMonthly;
            isLoadingPageType = false;
          });
        } else {
          throw Exception('API returned failure');
        }
      } else {
        throw Exception('Server error ${response.statusCode}');
      }
    } catch (e) {
      setState(() => isLoadingPageType = false);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to fetch page type data: $e')),
        );
      }
    }
  }

  Widget buildGroupedBarChart({
    required String title,
    required List<String> labels,
    required List<double> parents,
    required List<double> children,
  }) {
    final maxVal = [...parents, ...children].fold<double>(0, (prev, e) => e > prev ? e : prev);
    final maxY = ((maxVal <= 40) ? 40 : (maxVal / 10).ceil() * 10).toDouble();

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: BarChart(
                BarChartData(
                  maxY: maxY,
                  barGroups: List.generate(labels.length, (index) {
                    return BarChartGroupData(
                      x: index,
                      barsSpace: 6,
                      barRods: [
                        BarChartRodData(
                          toY: parents[index].toDouble(),
                          color: Colors.blue,
                          width: 12,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        BarChartRodData(
                          toY: children[index].toDouble(),
                          color: Colors.green,
                          width: 12,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    );
                  }),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 10,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          return Text(value.toInt().toString());
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() >= 0 && value.toInt() < labels.length) {
                            return SideTitleWidget(
                              axisSide: meta.axisSide,
                              child: Text(labels[value.toInt()], style: const TextStyle(fontSize: 12)),
                            );
                          } else {
                            return const SizedBox.shrink();
                          }
                        },
                      ),
                    ),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(show: true),
                  borderData: FlBorderData(show: false),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: const [
                Icon(Icons.circle, color: Colors.blue, size: 12),
                SizedBox(width: 4),
                Text('Parent'),
                SizedBox(width: 16),
                Icon(Icons.circle, color: Colors.green, size: 12),
                SizedBox(width: 4),
                Text('Child'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildCategoryBarChart({
    required String title,
    required List<String> labels,
    required Map<String, List<double>> data,
  }) {
    final categoryColors = {
      'alphabet': Colors.red,
      'numbers': Colors.orange,
      'colours': Colors.green,
      'shapes': Colors.blue,
    };

    final maxVal = data.values
        .expand((list) => list)
        .fold<double>(0, (prev, e) => e > prev ? e : prev);
    final maxY = ((maxVal <= 40) ? 40 : (maxVal / 10).ceil() * 10).toDouble();

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 320,
              child: BarChart(
                BarChartData(
                  maxY: maxY,
                  barGroups: List.generate(labels.length, (index) {
                    return BarChartGroupData(
                      x: index,
                      barsSpace: 4,
                      barRods: data.entries.map((entry) {
                        return BarChartRodData(
                          toY: entry.value[index].toDouble(),
                          color: categoryColors[entry.key],
                          width: 8,
                          borderRadius: BorderRadius.circular(3),
                        );
                      }).toList(),
                    );
                  }),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 10,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          return Text(value.toInt().toString());
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() >= 0 && value.toInt() < labels.length) {
                            return SideTitleWidget(
                              axisSide: meta.axisSide,
                              child: Text(labels[value.toInt()], style: const TextStyle(fontSize: 12)),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(show: true),
                  borderData: FlBorderData(show: false),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              children: categoryColors.entries.map((entry) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, color: entry.value, size: 12),
                    const SizedBox(width: 4),
                    Text(entry.key[0].toUpperCase() + entry.key.substring(1)),
                  ],
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildPageTypeChart({
    required String title,
    required List<String> labels,
    required Map<String, Map<String, List<double>>> data,
  }) {
    final typeColors = {
      'activity': Colors.blue,
      'lesson': Colors.orange,
      'quiz': Colors.green,
    };

    final maxVal = data.values
        .expand((typeMap) => typeMap.values.expand((list) => list))
        .fold<double>(0, (prev, e) => e > prev ? e : prev);
    final maxY = ((maxVal <= 40) ? 40 : (maxVal / 10).ceil() * 10).toDouble();

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 320,
              child: BarChart(
                BarChartData(
                  maxY: maxY,
                  barGroups: List.generate(labels.length, (monthIndex) {
                    return BarChartGroupData(
                      x: monthIndex,
                      barsSpace: 4,
                      barRods: typeColors.keys.map((type) {
                        final total = data.values
                            .map((typeMap) => typeMap[type]![monthIndex])
                            .fold<double>(0, (sum, val) => sum + val);
                        return BarChartRodData(
                          toY: total,
                          color: typeColors[type],
                          width: 8,
                          borderRadius: BorderRadius.circular(3),
                        );
                      }).toList(),
                    );
                  }),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 10,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          return Text(value.toInt().toString());
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() >= 0 && value.toInt() < labels.length) {
                            return SideTitleWidget(
                              axisSide: meta.axisSide,
                              child: Text(labels[value.toInt()], style: const TextStyle(fontSize: 12)),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(show: true),
                  borderData: FlBorderData(show: false),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              children: typeColors.entries.map((entry) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, color: entry.value, size: 12),
                    const SizedBox(width: 4),
                    Text(entry.key[0].toUpperCase() + entry.key.substring(1)),
                  ],
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) {
      return const Center(
        child: Text(
          'This page is only accessible on the web.',
          style: TextStyle(fontSize: 18, color: Colors.redAccent),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Reports Overview', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : buildGroupedBarChart(
            title: 'Monthly Registrations in ${DateTime.now().year}',
            labels: months,
            parents: parentRegistrations,
            children: childRegistrations,
          ),
          const SizedBox(height: 40),
          isLoadingCategory
              ? const Center(child: CircularProgressIndicator())
              : buildCategoryBarChart(
            title: 'Monthly Attempts by Category (${DateTime.now().year})',
            labels: months,
            data: categoryAttempts,
          ),
          const SizedBox(height: 40),
          isLoadingPageType
              ? const Center(child: CircularProgressIndicator())
              : buildPageTypeChart(
            title: 'Monthly Attempts by Page Type (${DateTime.now().year})',
            labels: months,
            data: categoryPageTypeData,
          ),
        ],
      ),
    );
  }
}
