import 'dart:math';
import 'package:alphakidz/api_helper.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'login.dart';
import 'parent/childpage.dart';
import 'parent/childList.dart';
import 'parent/alphabet.dart';
import 'parent/numbers.dart';
import 'parent/shapes.dart';
import 'parent/colours.dart';
import 'parent/dashboardParent.dart';
import 'parent/news.dart';
import 'parent/parentprofile.dart';
import 'parent/previewchild.dart';
import 'parent/timemonitoring.dart';
import 'parent/regchild.dart';
import 'parent/learning.dart';

class HomePage extends StatefulWidget {
  final bool loggedIn;
  final String username;
  final String? parentUsername;
  final String? selectedChildID;
  final String? parentID;
  final String? childID;
  final String? childName;

  const HomePage({
    super.key,
    this.loggedIn = false,
    this.username = 'Guest',
    this.parentUsername,
    this.selectedChildID,
    this.parentID,
    this.childID,
    this.childName,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late bool loggedIn;
  late String username;
  String? parentUsername;
  String? selectedChildID;
  String? parentID;
  String? childID;

  final List<String> avatarUrls = [
    "assets/avatars/avatar1.jpg",
    "assets/avatars/avatar2.jpg",
    "assets/avatars/avatar3.jpg",
    "assets/avatars/avatar4.png",
  ];

  late String selectedAvatar;
  List<Map<String, String>> children = [];
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    loggedIn = widget.loggedIn;
    username = widget.username;
    parentUsername = widget.parentUsername;
    selectedChildID = widget.selectedChildID;
    parentID = widget.parentID;
    childID = widget.childID; // ✅ Add this line
    selectedAvatar = avatarUrls[Random().nextInt(avatarUrls.length)];
    _sendVisitData();
  }

  Future<void> _sendVisitData() async {
    final url = ApiHelper.getUrl('visit_access.php');
    try {
      final response = await http.post(Uri.parse(url));
      debugPrint('Visit API status: ${response.statusCode}');
      debugPrint('Visit API response: ${response.body}');
    } catch (e) {
      debugPrint('Error sending visit data: $e');
    }
  }

  void _navigateToLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    ).then((result) {
      if (result != null && result is Map<String, dynamic>) {
        setState(() {
          loggedIn = result['loggedIn'] ?? false;
          username = result['username'] ?? 'Guest';
          parentUsername = null;
          children.clear();
          _selectedIndex = 0;
        });
      }
    });
  }

  void _showLoginRequiredDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Login Required'),
        content: const Text('You must be logged in to perform this action.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _navigateToLogin();
            },
            child: const Text('Login'),
          ),
        ],
      ),
    );
  }

  void _showAccessDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: const [
            Icon(Icons.lock, color: Colors.deepOrange),
            SizedBox(width: 8),
            Text('Locked'),
          ],
        ),
        content: const Text('Please log in to access this section.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _navigateToLogin();
            },
            child: const Text('Login'),
          ),
        ],
      ),
    );
  }

  void _showChildAccessDialog() {
    if (!loggedIn) {
      _showLoginRequiredDialog();
    } else {
      Navigator.pop(context);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChildListPage(initialChildren: children),
        ),
      ).then((updatedChildren) {
        if (updatedChildren != null &&
            updatedChildren is List<Map<String, String>>) {
          setState(() {
            children = updatedChildren;
          });
        }
      });
    }
  }

  void _onItemTappedGuarded(int index) {
    if (!loggedIn) {
      _showLoginRequiredDialog();
      return;
    }
    setState(() {
      _selectedIndex = index;
    });
    Navigator.pop(context);
  }

  String _getGreetingTime() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Morning";
    if (hour < 17) return "Afternoon";
    return "Evening";
  }

  Future<bool> _confirmLogout() async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    bool isChildUser = loggedIn && childID != null && parentUsername == null;
    bool isGuest = !loggedIn || username == 'Guest';
    debugPrint("loggedIn: $loggedIn, childID: $childID, parentUsername: $parentUsername");
    return Scaffold(
      drawer: parentUsername == null
          ? Drawer(
        child: SafeArea(
          child: Column(
            children: [
              UserAccountsDrawerHeader(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.deepPurple, Colors.purpleAccent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                currentAccountPicture: CircleAvatar(
                  backgroundImage:
                  loggedIn ? AssetImage(selectedAvatar) : null,
                  backgroundColor: loggedIn
                      ? Colors.transparent
                      : Colors.grey.shade300,
                  child: !loggedIn
                      ? const Icon(Icons.person,
                      size: 40, color: Colors.white)
                      : null,
                ),
                accountName: Text(
                    loggedIn ? (widget.childName ?? username) : 'Guest'),
                accountEmail: Text(loggedIn
                    ? 'Child Learning Account'
                    : 'Guest User'),
              ),

              if (!isChildUser) ...[
                ListTile(
                  leading: const Icon(Icons.home),
                  title: const Text('Home'),
                  selected: _selectedIndex == 0,
                  onTap: () => _onItemTappedGuarded(0),
                ),
                ListTile(
                  leading: const Icon(Icons.child_care),
                  title: const Text('Child'),
                  selected: _selectedIndex == 1,
                  onTap: () => _onItemTappedGuarded(1),
                ),
                ListTile(
                  leading: const Icon(Icons.article),
                  title: const Text('News'),
                  selected: _selectedIndex == 2,
                  onTap: () => _onItemTappedGuarded(2),
                ),
                ListTile(
                  leading: const Icon(Icons.book),
                  title: const Text('Learning'),
                  selected: _selectedIndex == 3,
                  onTap: () => _onItemTappedGuarded(3),
                ),
                ListTile(
                  leading: const Icon(Icons.settings),
                  title: const Text('Settings'),
                  selected: _selectedIndex == 4,
                  onTap: () => _onItemTappedGuarded(4),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      if (loggedIn) {
                        bool confirmed = await _confirmLogout();
                        if (confirmed) {
                          setState(() {
                            loggedIn = false;
                            username = 'Guest';
                            parentUsername = null;
                            parentID = null;
                            children.clear();
                            _selectedIndex = 0;
                          });
                          Navigator.pop(context);
                        }
                      } else {
                        Navigator.pop(context);
                        _navigateToLogin();
                      }
                    },
                    icon:
                    Icon(loggedIn ? Icons.logout : Icons.login),
                    label: Text(loggedIn ? 'Logout' : 'Login'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white60,
                      foregroundColor: Colors.deepPurple,
                      minimumSize: const Size.fromHeight(40),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ]
            ],
          ),
        ),
      )
          : null,

      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        leading: parentUsername != null
            ? IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => ParentDashboard(
                  username: parentUsername!,
                  parentID: parentID ?? '',
                ),
              ),
            );
          },
        )
            : null,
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
                  widget.childName ?? username,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 20),
                if (widget.childName != null)
                  Text("You're learning as ${widget.childName!}",
                      style: const TextStyle(
                          fontSize: 16, color: Colors.deepPurple)),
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
                          children: _buildActivityCards(isGuest),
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
                        children: _buildActivityCards(isGuest),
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

  List<Widget> _buildActivityCards(bool isGuest) {
    return [
      ActivityCard(
        title: "Alphabet",
        icon: Icons.text_fields,
        onTap: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => AlphabetPage(
          parentID: isGuest ? 'guest' : parentID ?? '',
          childID: isGuest ? 'guest' : childID ?? '',
          childName: isGuest ? 'Guest' : (widget.childName ?? username),
        ))),
      ),
      ActivityCard(
        title: "Numbers",
        icon: Icons.format_list_numbered,
        onTap: () {
          if (isGuest) {
            _showAccessDeniedDialog();
          } else {
            Navigator.push(
                context, MaterialPageRoute(builder: (_) => NumbersPage(
              parentID: parentID ?? '',
              childID: childID ?? '',
              childName: widget.childName ?? username,
            )));
          }
        },
      ),
      ActivityCard(
        title: "Shapes",
        icon: Icons.crop_square,
        onTap: () {
          if (isGuest) {
            _showAccessDeniedDialog();
          } else {
            Navigator.push(
                context, MaterialPageRoute(builder: (_) => ShapesPage(
              parentID: parentID ?? '',
              childID: childID ?? '',
              childName: widget.childName ?? username,
            )));
          }
        },
      ),
      ActivityCard(
        title: "Colours",
        icon: Icons.palette,
        onTap: () {
          if (isGuest) {
            _showAccessDeniedDialog();
          } else {
            Navigator.push(
                context, MaterialPageRoute(builder: (_) => ColoursPage(
              parentID: parentID ?? '',
              childID: childID ?? '',
              childName: widget.childName ?? username,
            )));
          }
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
