import 'dart:math';
import 'package:flutter/material.dart';
import 'alphabet.dart';
import 'numbers.dart';
import 'shapes.dart';
import 'colours.dart';
import 'package:alphakidz/services/record_activity.dart';


class LearningDashboard extends StatefulWidget {
  final String parentID;
  final String childID;
  final String childName;

  const LearningDashboard({
    super.key,
    required this.parentID,
    required this.childID,
    required this.childName,
  });

  @override
  State<LearningDashboard> createState() => _LearningDashboardState();
}

class _LearningDashboardState extends State<LearningDashboard> {
  final List<String> avatarUrls = [
    "assets/avatars/avatar1.jpg",
    "assets/avatars/avatar2.jpg",
    "assets/avatars/avatar3.jpg",
    "assets/avatars/avatar4.png",
  ];

  late String selectedAvatar;

  @override
  void initState() {
    super.initState();

    recordActivity(
      action: 'access',
      page: 'learningdashboard',
      childID: widget.childID,
    );

    // Debug: Values received from previous screen
    print("📦 Received in LearningDashboard:");
    print("👨‍👩‍👧‍👦 parentID: ${widget.parentID}");
    print("🧒 childID: ${widget.childID}");
    print("📛 childName: ${widget.childName}");

    selectedAvatar = avatarUrls[Random().nextInt(avatarUrls.length)];
  }

  @override
  void dispose() {
    recordActivity(
      action: 'exited',
      page: 'learningdashboard',
      childID: widget.childID,
    );
    super.dispose();
  }


  String _getGreetingTime() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Morning";
    if (hour < 17) return "Afternoon";
    return "Evening";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        leading: IconButton(
          icon: const Icon(Icons.home, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Row(
          children: const [
            Text(
              'Welcome to ',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: Colors.white,
              ),
            ),
            Text(
              'Alpha Kidz',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: Color(0xFFFFD54F),
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.school, color: Colors.white),
          ],
        ),
      ),
      body: Stack(
        children: [
          SizedBox.expand(
            child: Image.asset('assets/background3.jpg', fit: BoxFit.cover),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Good ${_getGreetingTime()}!",
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(
                  widget.childName,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 20),
                Text(
                  "You're learning as ${widget.childName}",
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.deepPurple,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Colors.orange, Colors.deepOrangeAccent],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    children: [
                      Text(
                        "Educate Them Right",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 10),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  "Child Category",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 10),
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth > 600) {
                      return SizedBox(
                        height: 120,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: _buildActivityCards(),
                        ),
                      );
                    } else {
                      return GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        childAspectRatio: 3 / 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        children: _buildActivityCards(),
                      );
                    }
                  },
                ),
                const SizedBox(height: 20),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Popular This Week!",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      "View All",
                      style: TextStyle(color: Colors.deepPurple),
                    ),
                  ],
                ),
                const BookCard(
                  title: "The Green Castle",
                  subtitle: "Suitable for 10 to 13 Years",
                  chapters: 7,
                  label: "Free",
                ),
                const BookCard(
                  title: "The Magic Tree",
                  subtitle: "Suitable for 7 to 9 Years",
                  chapters: 5,
                  label: "Prime",
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildActivityCards() {
    return [
      ActivityCard(
        title: "Alphabet",
        icon: Icons.text_fields,
        onTap: () {
          print("📤 Sending to AlphabetPage:");
          print("👨‍👩‍👧‍👦 parentID: ${widget.parentID}");
          print("🧒 childID: ${widget.childID}");
          print("📛 childName: ${widget.childName}");
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AlphabetPage(
                parentID: widget.parentID,
                childID: widget.childID,
                childName: widget.childName,
              ),
            ),
          );
        },
      ),
      ActivityCard(
        title: "Numbers",
        icon: Icons.format_list_numbered,
        onTap: () {
          print("📤 Sending to NumbersPage:");
          print("👨‍👩‍👧‍👦 parentID: ${widget.parentID}");
          print("🧒 childID: ${widget.childID}");
          print("📛 childName: ${widget.childName}");
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => NumbersPage(
                parentID: widget.parentID,
                childID: widget.childID,
                childName: widget.childName,
              ),
            ),
          );
        },
      ),
      ActivityCard(
        title: "Shapes",
        icon: Icons.crop_square,
        onTap: () {
          print("📤 Sending to ShapesPage:");
          print("👨‍👩‍👧‍👦 parentID: ${widget.parentID}");
          print("🧒 childID: ${widget.childID}");
          print("📛 childName: ${widget.childName}");
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ShapesPage(
                parentID: widget.parentID,
                childID: widget.childID,
                childName: widget.childName,
              ),
            ),
          );
        },
      ),
      ActivityCard(
        title: "Colours",
        icon: Icons.palette,
        onTap: () {
          print("📤 Sending to ColoursPage:");
          print("👨‍👩‍👧‍👦 parentID: ${widget.parentID}");
          print("🧒 childID: ${widget.childID}");
          print("📛 childName: ${widget.childName}");
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ColoursPage(
                parentID: widget.parentID,
                childID: widget.childID,
                childName: widget.childName,
              ),
            ),
          );
        },
      ),
    ];
  }
}

class ActivityCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback? onTap;

  const ActivityCard({
    super.key,
    required this.title,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        child: Container(
          width: 120,
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32, color: Colors.deepPurple),
              const SizedBox(height: 10),
              Text(title, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class BookCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final int chapters;
  final String label;

  const BookCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.chapters,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: ListTile(
        leading: const Icon(Icons.book, color: Colors.deepPurple),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("$subtitle\nChapters: $chapters"),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: label == 'Free' ? Colors.green : Colors.orange,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(label, style: const TextStyle(color: Colors.white)),
        ),
        isThreeLine: true,
      ),
    );
  }
}
