// record_page.dart
import 'dart:convert';
import 'package:alphakidz/api_helper.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class RecordPage extends StatefulWidget {
  const RecordPage({super.key});

  @override
  State<RecordPage> createState() => _RecordPageState();
}

class _RecordPageState extends State<RecordPage> {
  String selectedRecord = 'Parent Registered';
  final List<String> records = ['Parent Registered', 'Child Registered'];
  final TextEditingController searchController = TextEditingController();
  DateTime? selectedDate;
  List<Map<String, dynamic>> dataList = [];
  bool isLoading = false;
  bool sortAscending = true;
  int? sortColumnIndex;
  String? sortColumnName;
  int? filteredParentID;

  int parentCount = 0;
  int childCount = 0;

  @override
  void initState() {
    super.initState();
    fetchTotalCounts();
    fetchData();
  }

  Future<void> fetchTotalCounts() async {
    final parentRes = await http.post(Uri.parse(ApiHelper.getUrl('getPC.php')), body: {
      'table': 'parent',
    });
    final childRes = await http.post(Uri.parse(ApiHelper.getUrl('getPC.php')), body: {
      'table': 'child',
    });

    if (parentRes.statusCode == 200 && childRes.statusCode == 200) {
      final parentJson = json.decode(parentRes.body);
      final childJson = json.decode(childRes.body);
      if (parentJson['success'] && childJson['success']) {
        setState(() {
          parentCount = parentJson['data'].length;
          childCount = childJson['data'].length;
        });
      }
    }
  }

  Future<void> fetchData() async {
    setState(() {
      isLoading = true;
    });

    final table = selectedRecord == 'Parent Registered' ? 'parent' : 'child';
    final search = searchController.text.trim();
    final sort = sortAscending ? 'asc' : 'desc';
    final sortBy = sortColumnName ?? 'registered_at';
    final dateStr = selectedDate != null
        ? selectedDate!.toIso8601String().substring(0, 10)
        : '';

    final body = {
      'table': table,
      'search': search,
      'sort': sort,
      'sort_by': sortBy,
      'date': dateStr,
    };

    if (filteredParentID != null && table == 'child') {
      body['filter_parentID'] = filteredParentID.toString();
    }

    final response = await http.post(
      Uri.parse(ApiHelper.getUrl('getPC.php')),
      body: body,
    );

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      if (jsonData['success']) {
        setState(() {
          dataList = List<Map<String, dynamic>>.from(jsonData['data']);
        });
      } else {
        setState(() {
          dataList = [];
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(jsonData['message'] ?? 'Error fetching data')),
        );
      }
    } else {
      setState(() {
        dataList = [];
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Server error: ${response.statusCode}')),
      );
    }

    setState(() {
      isLoading = false;
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
      fetchData();
    }
  }

  void _clearDate() {
    setState(() {
      selectedDate = null;
    });
    fetchData();
  }

  void resetFilterToParent() {
    setState(() {
      selectedRecord = 'Parent Registered';
      filteredParentID = null;
      searchController.clear();
    });
    fetchData();
  }

  String mapDisplayNameToField(String col) {
    switch (col) {
      case 'Parent ID': return 'parentID';
      case 'Username': return 'username';
      case 'Name': return 'name';
      case 'Email': return 'email';
      case 'Phone': return 'phoneNumber';
      case 'Status': return 'status';
      case 'Registered At': return 'registered_at';
      case 'Child ID': return 'childID';
      case 'Age': return 'age';
      case 'Gender': return 'gender';
      case 'Learning Level': return 'learningLevel';
      case 'Child Registered': return 'child_count';
      default: return 'registered_at';
    }
  }

  Widget buildDataTable() {
    if (dataList.isEmpty) {
      return const Center(child: Text('No record available', style: TextStyle(fontSize: 16)));
    }

    final columns = selectedRecord == 'Parent Registered'
        ? [
      'Parent ID',
      'Username',
      'Name',
      'Email',
      'Phone',
      'Status',
      'Registered At',
      'Child Registered',
    ]
        : [
      'Child ID',
      'Name',
      'Age',
      'Gender',
      'Learning Level',
      'Status',
      'Registered At',
      'Parent ID',
    ];

    return Scrollbar(
      thumbVisibility: true,
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: IntrinsicWidth(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: MediaQuery.of(context).size.width,
              ),
              child: DataTable(
                headingRowColor: MaterialStateProperty.all(Colors.grey.shade200),
                sortAscending: sortAscending,
                sortColumnIndex: sortColumnIndex,
                columns: columns.asMap().entries.map((entry) {
                  final col = entry.value;
                  return DataColumn(
                    label: Text(col, style: const TextStyle(fontWeight: FontWeight.bold)),
                    onSort: (columnIndex, ascending) {
                      setState(() {
                        sortColumnIndex = columnIndex;
                        sortColumnName = mapDisplayNameToField(col);
                        sortAscending = ascending;
                      });
                      fetchData();
                    },
                  );
                }).toList(),
                rows: dataList.map((data) {
                  final cells = selectedRecord == 'Parent Registered'
                      ? [
                    data['parentID'].toString(),
                    data['username'],
                    data['name'],
                    data['email'],
                    data['phoneNumber'],
                    data['status'],
                    data['registered_at'],
                    data['child_count']?.toString() ?? '0',
                  ]
                      : [
                    data['childID'].toString(),
                    data['name'],
                    data['age'].toString(),
                    data['gender'],
                    data['learningLevel'],
                    data['status'],
                    data['registered_at'],
                    data['parentID'].toString(),
                  ];

                  return DataRow(
                    cells: cells.asMap().entries.map((entry) {
                      final cell = entry.value;
                      final isChildCountColumn = selectedRecord == 'Parent Registered' && entry.key == 7;
                      return DataCell(
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 200),
                          child: GestureDetector(
                            child: Text(
                              cell,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: isChildCountColumn ? Colors.blue : null,
                                decoration: null,
                              ),
                            ),
                            onTap: isChildCountColumn
                                ? () {
                              setState(() {
                                selectedRecord = 'Child Registered';
                                filteredParentID = int.tryParse(data['parentID'].toString());
                              });
                              fetchData();
                            }
                                : null,
                          ),
                        ),
                      );
                    }).toList(),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) {
      return const Center(
        child: Text(
          'This page is only available on the web.',
          style: TextStyle(fontSize: 18, color: Colors.redAccent),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Record Management', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Total Parents: $parentCount', style: const TextStyle(fontSize: 14)),
                    Text('Total Children: $childCount', style: const TextStyle(fontSize: 14)),
                  ],
                )
              ],
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 20,
              runSpacing: 15,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                DropdownButton<String>(
                  value: selectedRecord,
                  items: records.map((record) => DropdownMenuItem(value: record, child: Text(record))).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedRecord = value!;
                      searchController.clear();
                      selectedDate = null;
                      sortColumnIndex = null;
                      sortColumnName = null;
                      filteredParentID = null;
                    });
                    fetchData();
                  },
                ),
                ElevatedButton.icon(
                  onPressed: filteredParentID != null ? resetFilterToParent : null,
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Back to Parent View'),
                ),
                SizedBox(
                  width: 250,
                  child: TextField(
                    controller: searchController,
                    decoration: const InputDecoration(
                      labelText: 'Search by name, ID, or phone',
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.search),
                    ),
                    onSubmitted: (_) => fetchData(),
                    onChanged: (value) {
                      if (value.isEmpty) fetchData();
                    },
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      sortAscending = !sortAscending;
                    });
                    fetchData();
                  },
                  child: Text(sortAscending ? 'Sort Descending' : 'Sort Ascending'),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _selectDate(context),
                      icon: const Icon(Icons.calendar_today),
                      label: Text(selectedDate == null
                          ? 'Filter by Date'
                          : '${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}'),
                    ),
                    if (selectedDate != null)
                      IconButton(
                        onPressed: _clearDate,
                        icon: const Icon(Icons.clear),
                        tooltip: 'Clear Date Filter',
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 30),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : buildDataTable(),
            ),
          ],
        ),
      ),
    );
  }
}
