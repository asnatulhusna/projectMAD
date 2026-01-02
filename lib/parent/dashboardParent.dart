import 'package:alphakidz/api_helper.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:alphakidz/services/record_activity.dart';
import 'regchild.dart';
import '../home.dart';
import 'news.dart';
import 'parentprofile.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../login.dart';
import 'previewchild.dart';
import 'timemonitoring.dart';
import 'learning.dart'; // Your learning page file

class ParentDashboard extends StatefulWidget {
  final String username;
  final String parentID;
  const ParentDashboard({
    super.key,
    required this.username,
    required this.parentID,
  });

  @override
  State<ParentDashboard> createState() => _ParentDashboardState();
}

class _ParentDashboardState extends State<ParentDashboard> {
  int _selectedIndex = 0;
  late Future<int> _childCountFuture;

  @override
  void initState() {
    super.initState();

    // Debug: show parentID when dashboard loads
    print("ParentDashboard: parentID=${widget.parentID}");

    // Start fetching child count immediately
    _childCountFuture = fetchChildCount(widget.parentID);

    // Record dashboard visit
    recordActivity(action: "Logged on", page: "dashboardParent");
  }

  Future<int> fetchChildCount(String parentID) async {
    final url = Uri.parse(ApiHelper.getUrl('getchildhomepage.php'));
    print('Fetching child count from API: $url with parentID=$parentID');

    final response = await http.post(url, body: {'parentID': parentID});

    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      if (decoded is List) {
        print('Fetched children count: ${decoded.length}');
        return decoded.length;
      } else {
        print('Unexpected API response format, expected List but got ${decoded.runtimeType}');
        return 0;
      }
    } else {
      print('Failed to fetch children, status code: ${response.statusCode}');
      return 0;
    }
  }

  Future<void> logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final parentID = prefs.getString('parentID');
    final sessionID = prefs.getString('session_id');
    if (parentID != null && sessionID != null) {
      await recordActivity(action: 'logout', page: 'dashboardParent');
    }
    await prefs.clear();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
          (route) => false,
    );
  }

  Widget parentDrawer() {
    return Drawer(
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
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, size: 40, color: Colors.deepPurple),
              ),
              accountName: Text(widget.username),
              accountEmail: const Text('Parent Account'),
            ),
            _buildDrawerItem(Icons.home, 'Home', 0),
            _buildDrawerItem(Icons.child_care, 'Child', 1),
            _buildDrawerItem(Icons.inbox, 'Inbox', 2),
            _buildDrawerItem(Icons.school, 'Learning', 3),
            _buildDrawerItem(Icons.settings, 'Settings', 4),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton.icon(
                onPressed: () => logout(context),
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white60,
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _widgetOptions() => <Widget>[
    _buildHomeSection(),
    ChildTabSection(username: widget.username, parentID: widget.parentID),
    _buildNewsSection(),
    LearningPage(parentID: widget.parentID),
    SettingsTabSection(parentID: widget.parentID),
  ];

  void _onItemTapped(int index) {
    Navigator.pop(context);
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _buildHomeSection() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Welcome back,', style: TextStyle(fontSize: 26, color: Colors.grey[700])),
          const SizedBox(height: 6),
          Text(
            widget.username,
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.deepPurple),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.deepPurple, Colors.purpleAccent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: Colors.deepPurple.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6)),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.family_restroom, size: 50, color: Colors.white),
                const SizedBox(width: 20),
                Expanded(
                  child: Text(
                    'Manage your children\'s learning journey easily from here.',
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          Text(
            'Quick Stats',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Colors.deepPurple[700]),
          ),
          const SizedBox(height: 16),
          FutureBuilder<int>(
            future: _childCountFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const CircularProgressIndicator();
              } else if (snapshot.hasError) {
                return Text('Error fetching children count');
              }
              final count = snapshot.data ?? 0;
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatCard(
                    icon: Icons.child_friendly,
                    label: 'Children',
                    value: count.toString(),
                    color: Colors.deepPurple,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 30),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.deepPurple[50],
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.deepPurple.shade100),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Next Steps',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
                SizedBox(height: 12),
                Text('- Register a new child if needed'),
                Text('- Check children\'s achievements'),
                Text('- Monitor learning progress'),
                Text('- Explore new courses'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      width: 100,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.25), blurRadius: 8, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, size: 36, color: color),
          const SizedBox(height: 10),
          Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(fontSize: 14, color: color.withOpacity(0.8), fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildNewsSection() => const NewsSection();

  Widget _buildDrawerItem(IconData icon, String title, int index) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      selected: _selectedIndex == index,
      onTap: () => _onItemTapped(index),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bodyContent = _widgetOptions();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF512DA8),
        automaticallyImplyLeading: false,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Row(
          children: [
            RichText(
              text: const TextSpan(
                text: 'Parent ',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white),
                children: [
                  TextSpan(
                    text: 'Dashboard',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFFD54F)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.family_restroom, color: Colors.white),
          ],
        ),
      ),
      drawer: parentDrawer(),
      body: bodyContent[_selectedIndex],
    );
  }
}

class ChildTabSection extends StatelessWidget {
  final String username;
  final String parentID;
  const ChildTabSection({super.key, required this.username, required this.parentID});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Container(
            color: Colors.deepPurple[50],
            child: const TabBar(
              labelColor: Colors.deepPurple,
              unselectedLabelColor: Colors.grey,
              indicatorColor: Colors.deepPurple,
              tabs: [
                Tab(icon: Icon(Icons.add), text: "Register Child"),
                Tab(icon: Icon(Icons.group), text: "Our Child"),
                Tab(icon: Icon(Icons.timer), text: "Time Monitoring"),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: TabBarView(
              children: [
                RegChildForm(username: username, parentID: parentID),
                PreviewChildPage(parentID: parentID),
                TimeMonitoringPage(parentID: parentID),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsTabSection extends StatefulWidget {
  final String parentID;
  const SettingsTabSection({super.key, required this.parentID});

  @override
  State<SettingsTabSection> createState() => _SettingsTabSectionState();
}

class _SettingsTabSectionState extends State<SettingsTabSection> with TickerProviderStateMixin {
  late TabController _subTabController;

  @override
  void initState() {
    super.initState();
    _subTabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _subTabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: Colors.deepPurple[50],
          child: TabBar(
            controller: _subTabController,
            labelColor: Colors.deepPurple,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.deepPurple,
            tabs: const [
              Tab(icon: Icon(Icons.person), text: "Parent Info"),
              Tab(icon: Icon(Icons.child_care), text: "Child Info"),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: TabBarView(
            controller: _subTabController,
            children: [
              ParentProfileTab(type: 'parent', parentID: widget.parentID),
              ParentProfileTab(type: 'child', parentID: widget.parentID),
            ],
          ),
        ),
      ],
    );
  }
}
