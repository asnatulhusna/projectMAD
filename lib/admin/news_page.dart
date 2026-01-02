import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class NewsAdminPage extends StatefulWidget {
  const NewsAdminPage({super.key});

  @override
  State<NewsAdminPage> createState() => _NewsAdminPageState();
}

class _NewsAdminPageState extends State<NewsAdminPage> {
  List<Map<String, dynamic>> newsList = [];
  bool isLoading = true;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController contentController = TextEditingController();
  final TextEditingController dateController = TextEditingController();

  int? editingNewsId;

  final String baseUrl = 'http://172.20.10.4/kidzlearn_api/news_api.php';

  @override
  void initState() {
    super.initState();
    dateController.text = _getTodayDate();
    fetchNews();
  }

  String _getTodayDate() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day
        .toString().padLeft(2, '0')}';
  }

  Future<void> fetchNews() async {
    setState(() => isLoading = true);
    final response = await http.get(Uri.parse('$baseUrl?action=view'));

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      if (result['success']) {
        setState(() {
          newsList = List<Map<String, dynamic>>.from(result['data']);
          isLoading = false;
        });
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to fetch news: ${response.statusCode}")),
      );
    }
  }

  Future<void> submitNews() async {
    if (!_formKey.currentState!.validate()) return;

    final uri = Uri.parse(baseUrl);
    final Map<String, String> body = {
      'action': editingNewsId == null ? 'add' : 'update',
      'title': titleController.text,
      'content': contentController.text,
      'date': dateController.text,
    };

    if (editingNewsId != null) {
      body['id'] = editingNewsId.toString();
    }

    final response = await http.post(uri, body: body);

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'])),
        );
        clearForm();
        fetchNews();
      }
    }
  }

  Future<void> deleteNews(int id) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      body: {'action': 'delete', 'id': id.toString()},
    );

    if (response.statusCode == 200) {
      final result = jsonDecode(response.body);
      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("News deleted")),
        );
        fetchNews();
      }
    }
  }

  void startEditing(Map<String, dynamic> news) {
    titleController.text = news['title'];
    contentController.text = news['content'];
    dateController.text = news['date'] ?? _getTodayDate();
    editingNewsId = int.tryParse(news['id'].toString());
  }

  void clearForm() {
    titleController.clear();
    contentController.clear();
    dateController.text = _getTodayDate();
    editingNewsId = null;
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(dateController.text) ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.deepPurple, // header background
              onPrimary: Colors.white, // header text color
              onSurface: Colors.deepPurple, // body text color
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Colors.deepPurple, // button text color
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        dateController.text =
        '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day
            .toString().padLeft(2, '0')}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        elevation: 4,
        centerTitle: false,
        title: const Text(
          'News Management',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            letterSpacing: 1.2,
            color: Colors.black87, // for better readability on white bg
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            // Left side: form (scrollable)
            Expanded(
              flex: 4,
              child: SingleChildScrollView(
                child: Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  shadowColor: Colors.deepPurpleAccent.withOpacity(0.3),
                  color: Colors.deepPurple.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: titleController,
                            decoration: InputDecoration(
                              labelText: 'News Title',
                              labelStyle:
                              TextStyle(color: Colors.deepPurple.shade700),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide:
                                BorderSide(color: Colors.deepPurple, width: 2),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(
                                    color: Colors.deepPurple.shade200,
                                    width: 1.5),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              prefixIcon:
                              Icon(Icons.title,
                                  color: Colors.deepPurple.shade400),
                            ),
                            validator: (value) =>
                            value == null || value.isEmpty
                                ? 'Enter title'
                                : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: contentController,
                            decoration: InputDecoration(
                              labelText: 'News Content',
                              labelStyle:
                              TextStyle(color: Colors.deepPurple.shade700),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide:
                                BorderSide(color: Colors.deepPurple, width: 2),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(
                                    color: Colors.deepPurple.shade200,
                                    width: 1.5),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              prefixIcon:
                              Icon(Icons.article,
                                  color: Colors.deepPurple.shade400),
                            ),
                            maxLines: 4,
                            validator: (value) =>
                            value == null || value.isEmpty
                                ? 'Enter content'
                                : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: dateController,
                            readOnly: true,
                            decoration: InputDecoration(
                              labelText: 'Date',
                              labelStyle:
                              TextStyle(color: Colors.deepPurple.shade700),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide:
                                BorderSide(color: Colors.deepPurple, width: 2),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(
                                    color: Colors.deepPurple.shade200,
                                    width: 1.5),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              prefixIcon:
                              Icon(Icons.date_range,
                                  color: Colors.deepPurple.shade400),
                              suffixIcon: IconButton(
                                icon: Icon(Icons.calendar_today,
                                    color: Colors.deepPurple),
                                onPressed: _selectDate,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            icon: Icon(
                                editingNewsId == null ? Icons.add : Icons.save,
                                color: Colors.white), // make icon white as well
                            label: Text(editingNewsId == null
                                ? 'Add News'
                                : 'Update News',
                              style: const TextStyle(color: Colors.white),),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: editingNewsId == null
                                  ? Colors.deepPurple
                                  : Colors.deepOrange,
                              minimumSize: const Size.fromHeight(50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 6,
                              shadowColor: Colors.white.withOpacity(
                                  0.4),
                              textStyle: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w600),
                            ),
                            onPressed: submitNews,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 20),

            // Right side: news list preview (scrollable)
            Expanded(
              flex: 5,
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Card(
                elevation: 6,
                shadowColor: Colors.deepPurpleAccent.withOpacity(0.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Scrollbar(
                  thumbVisibility: true,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: newsList.length,
                    itemBuilder: (context, index) {
                      final news = newsList[index];
                      return Card(
                        elevation: 4,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        shadowColor: Colors.deepPurpleAccent.withOpacity(0.2),
                        child: ListTile(
                          contentPadding:
                          const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 14),
                          title: Text(
                            news['title'],
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Colors.deepPurple.shade800,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  news['content'],
                                  style:
                                  TextStyle(
                                      fontSize: 15, color: Colors.grey[800]),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Date: ${news['date']}',
                                  style: TextStyle(
                                    fontStyle: FontStyle.italic,
                                    fontSize: 13,
                                    color: Colors.deepPurple.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          trailing: Wrap(
                            spacing: 8,
                            children: [
                              IconButton(
                                icon: Icon(Icons.edit,
                                    color: Colors.deepPurple.shade700),
                                tooltip: 'Edit News',
                                onPressed: () => startEditing(news),
                              ),
                              IconButton(
                                icon: const Icon(
                                    Icons.delete, color: Colors.redAccent),
                                tooltip: 'Delete News',
                                onPressed: () =>
                                    deleteNews(
                                        int.parse(news['id'].toString())),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}