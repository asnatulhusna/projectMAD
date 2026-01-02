import 'dart:math';
import 'package:flutter/material.dart';
import 'alphabet.dart';
import 'shapes.dart';
import 'numbers.dart';
import 'colours.dart';
import 'childList.dart';
import '../login.dart';

class CategoryScreen extends StatefulWidget {
  final String parentID;
  final String childID;
  final String childName;

  const CategoryScreen({
    super.key,
    required this.parentID,
    required this.childID,
    required this.childName,
  });

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  bool loggedIn = false;
  String username = "Guest";

  final List<String> avatarUrls = [
    "assets/background2.jpg",
  ];

  late String selectedAvatar;

  List<Map<String, String>> children = [];

  @override
  void initState() {
    super.initState();
    selectedAvatar = avatarUrls[Random().nextInt(avatarUrls.length)];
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

  void _showChildAccessDialog() {
    if (!loggedIn) {
      _showLoginRequiredDialog();
    } else {
      Navigator.pop(context); // close drawer
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ChildListPage(initialChildren: children),
        ),
      ).then((updatedChildren) {
        if (updatedChildren != null && updatedChildren is List<Map<String, String>>) {
          setState(() {
            children = updatedChildren;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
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
                  backgroundColor:
                  loggedIn ? Colors.transparent : Colors.grey.shade300,
                  child: !loggedIn
                      ? const Icon(Icons.person, size: 40, color: Colors.white)
                      : null,
                ),
                accountName: Text(loggedIn ? username : 'Guest'),
                accountEmail:
                Text(loggedIn ? 'Welcome back!' : 'Not logged in'),
              ),
              ListTile(
                leading: const Icon(Icons.home),
                title: const Text('Home'),
                onTap: () {
                  Navigator.pop(context); // close drawer
                  Navigator.pushReplacementNamed(context, '/'); // assuming HomePage route is '/'
                },
              ),
              ListTile(
                leading: const Icon(Icons.category),
                title: const Text('Category'),
                onTap: () {
                  Navigator.pop(context);
                  // Already on Category, no navigation needed or you could refresh
                },
              ),
              ListTile(
                leading: const Icon(Icons.child_care),
                title: const Text('Child'),
                onTap: _showChildAccessDialog,
              ),
              const Spacer(),
              if (!loggedIn)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _navigateToLogin();
                    },
                    icon: const Icon(Icons.login),
                    label: const Text('Login'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      minimumSize: const Size.fromHeight(40),
                    ),
                  ),
                ),
              if (loggedIn)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        loggedIn = false;
                        username = 'Guest';
                        children.clear();
                      });
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.logout),
                    label: const Text('Logout'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      minimumSize: const Size.fromHeight(40),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: const Text('CATEGORY PAGE'),
        actions: [
          if (!loggedIn)
            TextButton.icon(
              onPressed: _navigateToLogin,
              icon: const Icon(Icons.login, color: Colors.white),
              label: const Text(
                "Login",
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: Stack(
        children: [
          SizedBox.expand(
            child: Image.asset(
              'assets/background2.jpg',
              fit: BoxFit.cover,
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: SizedBox(
                  width: 350,
                  child: GridView.count(
                    shrinkWrap: true,
                    crossAxisCount: 1,
                    mainAxisSpacing: 20,
                    childAspectRatio: 3,
                    children: [
                      GestureDetector(
                        onTap: () {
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
                        child: const FunBox(
                          title: 'Alphabet',
                          icon: Icons.sort_by_alpha,
                          colors: [Colors.pink, Colors.pinkAccent],
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => ShapesPage(
                                  parentID: widget.parentID,
                                  childID: widget.childID,
                                  childName: widget.childName,
                                ),
                            )
                          );
                        },
                        child: const FunBox(
                          title: 'Shapes',
                          icon: Icons.category,
                          colors: [Colors.blue, Colors.lightBlueAccent],
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => NumbersPage(
                                parentID: widget.parentID,
                                childID: widget.childID,
                                childName: widget.childName,
                              ),
                            )
                          );
                        },
                        child: const FunBox(
                          title: 'Numbers',
                          icon: Icons.exposure_plus_1,
                          colors: [Colors.green, Colors.lightGreenAccent],
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => ColoursPage(
                                  parentID: widget.parentID,
                                  childID: widget.childID,
                                  childName: widget.childName,
                                ),
                            )
                          );
                        },
                        child: const FunBox(
                          title: 'Colours',
                          icon: Icons.palette,
                          colors: [Colors.redAccent, Colors.orangeAccent],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FunBox extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Color> colors;

  const FunBox({
    super.key,
    required this.title,
    required this.icon,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(3, 3),
          )
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 36),
          const SizedBox(width: 20),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
