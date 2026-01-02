import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:alphakidz/api_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'learningdashboard.dart';
import 'package:alphakidz/services/record_activity.dart';
import 'learning.dart';

class LearningPage extends StatefulWidget {
  final String parentID;

  const LearningPage({super.key, required this.parentID});

  @override
  State<LearningPage> createState() => _LearningPageState();
}

class _LearningPageState extends State<LearningPage> {
  late Future<List<Map<String, dynamic>>> _childrenFuture;

  @override
  void initState() {
    super.initState();

    recordActivity(
      action: 'access',
      page: 'learning section',
      childID: 'XXXX',
    );

    _childrenFuture = fetchChildren();
  }

  @override
  void dispose() {
    recordActivity(
      action: 'exited',
      page: 'learning section',
      childID: 'XXXX',
    );
    super.dispose();
  }

  Future<List<Map<String, dynamic>>> fetchChildren() async {
    final url = Uri.parse(ApiHelper.getUrl('learningchildacc.php'));
    final response = await http.post(url, body: {'parentID': widget.parentID});

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    } else {
      throw Exception('Failed to load children: ${response.statusCode}');
    }
  }

  void _selectChild(Map<String, dynamic> child) async {
    final String childID = child['childID'].toString();
    final String childName = child['name'] ?? '';

    if (childID.isEmpty || childName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid child data. Please try again.")),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('childID', childID);
    await prefs.setString('childName', childName);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LearningDashboard(
          parentID: widget.parentID,
          childID: childID,
          childName: childName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.deepPurple.shade50,
      body: Padding(
        padding: const EdgeInsets.only(top: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40 , vertical: 10),
              child: Text(
                "Hye Kids, choose your account to begin learning journey!",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.deepPurple,
                ),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _childrenFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text("Error: ${snapshot.error}"));
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text("No child accounts found."));
                  }

                  final children = snapshot.data!;
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: children.length,
                    itemBuilder: (context, index) {
                      final child = children[index];
                      final avatarFile = child['avatar'] ?? 'default.png';

                      return Card(
                        elevation: 5,
                        margin: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ListTile(
                          onTap: () => _selectChild(child),
                          contentPadding: const EdgeInsets.all(16),
                          leading: CircleAvatar(
                            radius: 32,
                            backgroundImage: AssetImage('assets/avatars/$avatarFile'),
                            backgroundColor: Colors.deepPurple.shade100,
                          ),
                          title: Text(
                            child['name'] ?? 'Unknown',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurple,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Row(
                              children: [
                                Icon(Icons.cake, color: Colors.purple[300], size: 20),
                                const SizedBox(width: 4),
                                Text("Age: ${child['age'] ?? '-'}"),
                                const SizedBox(width: 16),
                                Icon(Icons.star, color: Colors.amber[700], size: 20),
                                const SizedBox(width: 4),
                                Text("Level: ${child['learningLevel'] ?? '-'}"),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
