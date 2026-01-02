import 'package:flutter/material.dart';
import 'childpage.dart';
import 'package:alphakidz/services/record_activity.dart';

class ChildListPage extends StatefulWidget {
  final List<Map<String, String>> initialChildren;

  const ChildListPage({Key? key, required this.initialChildren}) : super(key: key);

  @override
  State<ChildListPage> createState() => _ChildListPageState();
}

class _ChildListPageState extends State<ChildListPage> {
  late List<Map<String, String>> children;

  @override
  void initState() {
    super.initState();
    children = List.from(widget.initialChildren);

    recordActivity(
      action: "access",
      page: "Learningpage",
      childID: "XXXX",
    );
  }

  @override
  void dispose() {
    recordActivity(
      action: "exited",
      page: "Learningpage",
      childID: "XXXX",
    );
  }


  Future<void> _addNewChild() async {
    final newChild = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ChildPage()),
    );

    if (newChild != null && newChild is Map<String, String>) {
      setState(() {
        children.add(newChild);
      });
    }
  }

  void _returnUpdatedChildren() {
    Navigator.pop(context, children);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Your Children"),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _returnUpdatedChildren,
            tooltip: "Save & Back",
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: children.isEmpty
                ? const Center(child: Text("No children added yet."))
                : ListView.builder(
              itemCount: children.length,
              itemBuilder: (context, index) {
                final child = children[index];
                return ListTile(
                  leading: const Icon(Icons.child_care, color: Colors.deepPurple),
                  title: Text(child['name'] ?? 'Unnamed Child'),
                  subtitle: Text("Age: ${child['age'] ?? 'N/A'}"),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text("Add New Child"),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                backgroundColor: Colors.deepPurple,
              ),
              onPressed: _addNewChild,
            ),
          ),
        ],
      ),
    );
  }
}
