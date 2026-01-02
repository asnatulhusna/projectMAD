import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async'; // For Timer
import 'package:alphakidz/api_helper.dart';

class PreviewChildPage extends StatefulWidget {
  final String parentID;
  const PreviewChildPage({super.key, required this.parentID});

  @override
  State<PreviewChildPage> createState() => _PreviewChildPageState();
}

class _PreviewChildPageState extends State<PreviewChildPage> {
  List<dynamic> children = [];
  bool isLoading = true;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    fetchChildren();

    // Auto-refresh every 5 seconds
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      fetchChildren();
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel(); // Cancel timer to avoid memory leaks
    super.dispose();
  }

  Future<void> fetchChildren() async {
    try {
      final url = Uri.parse(ApiHelper.getUrl('previewchild.php'));
      final response = await http.post(url, body: {
        'parentID': widget.parentID,
      });

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            children = data;
            isLoading = false;
          });
        }
      } else {
        throw Exception('Failed to load children');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Widget _buildChildCard(Map child) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.deepPurpleAccent, width: 2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundImage: AssetImage('assets/avatars/${child['avatar']}'),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  child['name'],
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),
                const SizedBox(height: 4),
                Text("Age: ${child['age']}", style: const TextStyle(fontSize: 16)),
                Text("Level: ${child['learningLevel']}", style: const TextStyle(fontSize: 16)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[100],
      child: isLoading
          ? const Center(child: CircularProgressIndicator())
          : children.isEmpty
          ? const Center(child: Text('No child registered.'))
          : ListView.builder(
        itemCount: children.length,
        itemBuilder: (context, index) => _buildChildCard(children[index]),
      ),
    );
  }
}
