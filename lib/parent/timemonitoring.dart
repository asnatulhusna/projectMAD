import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'dart:convert';
import 'package:alphakidz/api_helper.dart';

class TimeMonitoringPage extends StatefulWidget {
  final String parentID;
  const TimeMonitoringPage({super.key, required this.parentID});

  @override
  State<TimeMonitoringPage> createState() => _TimeMonitoringPageState();
}

class _TimeMonitoringPageState extends State<TimeMonitoringPage> {
  List<dynamic> _activityData = [];
  String _selectedChild = '';
  String _selectedChildName = '';
  Map<String, int> _selectedChildPageTimes = {};
  String _selectedRange = '24hours';
  Timer? _timer;

  static const List<String> _trackedPages = [
    'alphabetactivitypage',
    'alphabetlessonpage',
    'alphabetquizpage',
    'coloursactivitypage',
    'colourslessonpage',
    'coloursquiz',
    'numbersactivitypage',
    'numberslessonpage',
    'numbersquizpage',
    'shapesactivitypage',
    'shapeslessonpage',
    'shapesquizpage',
  ];

  @override
  void initState() {
    super.initState();
    fetchActivityData();
    _startAutoRefresh();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startAutoRefresh() {
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      fetchActivityData();
    });
  }

  Future<void> fetchActivityData() async {
    final url = Uri.parse(ApiHelper.getUrl('timemonitoring.php'));
    final response = await http.post(url, body: {
      'parentID': widget.parentID,
      'range': _selectedRange,
    });

    if (response.statusCode == 200) {
      setState(() {
        _activityData = jsonDecode(response.body);
        _selectedChild = '';
        _selectedChildName = '';
        _selectedChildPageTimes = {};
      });

      // Debug: log raw API output
      print("Raw activity data: ${response.body}");
    }
  }

  String formatMinutesToHours(int minutes) {
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (hours > 0) {
      return '${hours}h ${mins}m';
    } else {
      return '${mins}m';
    }
  }

  // Helper to extract type from page name
  String getTypeFromPage(String page) {
    final lower = page.toLowerCase();
    if (lower.contains('quiz')) return 'Quiz';
    if (lower.contains('lesson')) return 'Lesson';
    if (lower.contains('activity')) return 'Activity';
    return 'Other';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Column(
        children: [
          // Filter dropdown
          Padding(
            padding: const EdgeInsets.only(top: 12.0, left: 16, right: 16),
            child: Row(
              children: [
                const Icon(Icons.filter_alt, color: Colors.deepPurple),
                const SizedBox(width: 10),
                DropdownButton<String>(
                  value: _selectedRange,
                  items: ['24hours', '7days', 'month', 'year']
                      .map((e) =>
                      DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedRange = value!;
                      fetchActivityData();
                    });
                  },
                ),
              ],
            ),
          ),

          const Divider(),
          const Text(
            'Usage Table',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          // Usage Table
          Expanded(
            child: ListView.builder(
              itemCount: _activityData.length,
              itemBuilder: (context, index) {
                final log = _activityData[index];
                final int totalTime = log['totalTime'] ?? 0;

                final Map<String, dynamic> pageTimes =
                Map<String, dynamic>.from(log['pagesSummary'] ?? {});

                // Map of module -> total minutes
                final Map<String, int> moduleTimes = {
                  'Alphabet': 0,
                  'Colours': 0,
                  'Numbers': 0,
                  'Shapes': 0,
                };

                // Map of module -> type -> total minutes
                final Map<String, Map<String, int>> moduleTypeTimes = {
                  'Alphabet': {'Activity': 0, 'Lesson': 0, 'Quiz': 0},
                  'Colours': {'Activity': 0, 'Lesson': 0, 'Quiz': 0},
                  'Numbers': {'Activity': 0, 'Lesson': 0, 'Quiz': 0},
                  'Shapes': {'Activity': 0, 'Lesson': 0, 'Quiz': 0},
                };

                pageTimes.forEach((page, minutesDynamic) {
                  final minutes = (minutesDynamic ?? 0) as int;
                  final pageLower = page.toLowerCase();
                  final type = getTypeFromPage(page);

                  if (pageLower.startsWith('alphabet')) {
                    moduleTimes['Alphabet'] =
                        moduleTimes['Alphabet']! + minutes;
                    moduleTypeTimes['Alphabet']![type] =
                        moduleTypeTimes['Alphabet']![type]! + minutes;
                  } else if (pageLower.startsWith('colours')) {
                    moduleTimes['Colours'] =
                        moduleTimes['Colours']! + minutes;
                    moduleTypeTimes['Colours']![type] =
                        moduleTypeTimes['Colours']![type]! + minutes;
                  } else if (pageLower.startsWith('numbers')) {
                    moduleTimes['Numbers'] =
                        moduleTimes['Numbers']! + minutes;
                    moduleTypeTimes['Numbers']![type] =
                        moduleTypeTimes['Numbers']![type]! + minutes;
                  } else if (pageLower.startsWith('shapes')) {
                    moduleTimes['Shapes'] =
                        moduleTimes['Shapes']! + minutes;
                    moduleTypeTimes['Shapes']![type] =
                        moduleTypeTimes['Shapes']![type]! + minutes;
                  }
                });

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedChild = log['childID'];
                      _selectedChildName = log['name'];
                      _selectedChildPageTimes =
                      Map<String, int>.fromEntries(
                        log['pagesSummary']?.entries.where(
                              (e) => _trackedPages.contains(e.key),
                        ) ??
                            [],
                      );
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                        vertical: 6, horizontal: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _selectedChild == log['childID']
                          ? Colors.deepPurple[50]
                          : Colors.white,
                      border:
                      Border.all(color: Colors.deepPurple.shade300),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.deepPurple.withOpacity(0.1),
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundImage: AssetImage(
                              'assets/avatars/${log['avatar']}'),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                log['name'],
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18),
                              ),
                              const SizedBox(height: 8),

                              // Table header
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 4),
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                        color: Colors
                                            .deepPurple.shade200,
                                        width: 1.5),
                                  ),
                                ),
                                child: Row(
                                  children: const [
                                    Expanded(
                                      flex: 3,
                                      child: Text('Module',
                                          style: TextStyle(
                                              fontWeight:
                                              FontWeight.bold)),
                                    ),
                                    Expanded(
                                      flex: 2,
                                      child: Text('Time Spent',
                                          style: TextStyle(
                                              fontWeight:
                                              FontWeight.bold)),
                                    ),
                                  ],
                                ),
                              ),

                              // Module rows with type breakdown
                              ...moduleTimes.entries.map((entry) {
                                final moduleName = entry.key;
                                final moduleTotal = entry.value;

                                return Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding:
                                      const EdgeInsets.symmetric(
                                          vertical: 6),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            flex: 3,
                                            child: Text(moduleName),
                                          ),
                                          Expanded(
                                            flex: 2,
                                            child: Text(formatMinutesToHours(
                                                moduleTotal)),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Show Quiz/Lesson/Activity times per module
                                    ...moduleTypeTimes[moduleName]!
                                        .entries
                                        .where((e) => e.value > 0)
                                        .map((typeEntry) {
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                            left: 16, bottom: 4),
                                        child: Text(
                                          '${typeEntry.key}: ${formatMinutesToHours(typeEntry.value)}',
                                          style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey[700]),
                                        ),
                                      );
                                    }).toList(),
                                  ],
                                );
                              }).toList(),
                            ],
                          ),
                        ),

                        // Total time
                        Container(
                          margin:
                          const EdgeInsets.only(left: 12, top: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.deepPurple.shade100,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            children: [
                              const Text('Total',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text(formatMinutesToHours(totalTime),
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}
