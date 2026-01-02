import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:alphakidz/services/record_activity.dart';
import 'package:http/http.dart' as http;

class NewsSection extends StatefulWidget {
  const NewsSection({super.key});

  @override
  State<NewsSection> createState() => _NewsSectionState();
}

class _NewsSectionState extends State<NewsSection> {
  List<NewsItem> newsList = [];
  bool isLoading = true;
  bool sortNewestFirst = true;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    fetchNews();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) => fetchNews());

    recordActivity(
      action: "access",
      page: "inbox",

    );
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();

    recordActivity(
      action: "exited",
      page: "inbox",
    );

    super.dispose();
  }


  Future<void> fetchNews() async {
    try {
      final response = await http.get(Uri.parse('http://172.20.10.4/kidzlearn_api/news_api.php?action=view'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final List list = data['data'];
          final fetchedNews = list.map((item) {
            return NewsItem(
              title: item['title'],
              description: item['content'],
              imageUrl: '',
              publishedAt: DateTime.parse(item['date']),
            );
          }).toList();

          setState(() {
            newsList = fetchedNews;
            isLoading = false;
          });
        }
      }
    } catch (e) {
      // Optionally handle error
    }
  }

  @override
  Widget build(BuildContext context) {
    final sortedNews = [...newsList];
    sortedNews.sort((a, b) => sortNewestFirst
        ? b.publishedAt.compareTo(a.publishedAt)
        : a.publishedAt.compareTo(b.publishedAt));

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Latest news',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.sort),
            tooltip: sortNewestFirst ? 'Oldest First' : 'Newest First',
            onPressed: () {
              setState(() {
                sortNewestFirst = !sortNewestFirst;
              });
            },
          )
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(12.0),
            child: Text(
              'Stay up-to-date with important announcements and updates from the KidzLearn team.',
              style: TextStyle(fontSize: 14, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: sortedNews.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final news = sortedNews[index];
                return GestureDetector(
                  onTap: () => showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: Text(news.title),
                      content: Text(news.description),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Close'),
                        )
                      ],
                    ),
                  ),
                  child: Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(news.title,
                                    style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold)),
                              ),
                              const Icon(Icons.notifications_active,
                                  color: Colors.red),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            news.description,
                            style: const TextStyle(
                                fontSize: 14, color: Colors.black87),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${news.publishedAt.day}/${news.publishedAt.month}/${news.publishedAt.year}',
                            style: const TextStyle(
                                fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class NewsItem {
  final String title;
  final String description;
  final String imageUrl;
  final DateTime publishedAt;

  NewsItem({
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.publishedAt,
  });
}
