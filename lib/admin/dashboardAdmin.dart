import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pie_chart/pie_chart.dart';
import 'package:alphakidz/api_helper.dart';
import 'news_page.dart'; // Adjust this import
import 'record_page.dart';
import 'modul_page.dart';
import 'report_page.dart';

/// Shared styles to keep consistency with dashboardParent theme
class CommonStyles {
  static final Color primaryColor = Colors.deepPurple;
  static final Gradient drawerHeaderGradient = const LinearGradient(
    colors: [Colors.deepPurple, Colors.white],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static final TextStyle drawerAccountNameStyle = const TextStyle(
    fontWeight: FontWeight.bold,
    fontSize: 20,
    color: Colors.white,
  );

  static final TextStyle drawerAccountEmailStyle = const TextStyle(
    color: Colors.white70,
  );

  static final TextStyle drawerUsernameLetterStyle = const TextStyle(
    fontSize: 48,
    fontWeight: FontWeight.bold,
    color: Colors.deepPurple,
  );

  static final Color drawerBackgroundColor = Colors.white;

  static final Color selectedMenuColor = Colors.black;
  // Change to MaterialAccentColor so shade700 works
  static final MaterialAccentColor unselectedMenuColor = Colors.deepPurpleAccent;

  static final Color appBarBackgroundColor = Colors.deepPurple;
}

class AdminDashboard extends StatefulWidget {
  final String username;

  const AdminDashboard({super.key, required this.username});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  String selectedMenu = 'Home';

  void _logout() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Widget _buildMenuItem(String title, IconData icon) {
    final isSelected = selectedMenu == title;
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected
            ? CommonStyles.selectedMenuColor
            : CommonStyles.unselectedMenuColor,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected
              ? CommonStyles.selectedMenuColor
              : CommonStyles.unselectedMenuColor.shade700,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
          fontSize: 16,
        ),
      ),
      selected: isSelected,
      selectedTileColor: CommonStyles.selectedMenuColor.withOpacity(0.15),
      onTap: () {
        setState(() {
          selectedMenu = title;
          Navigator.pop(context);
        });
      },
      hoverColor: CommonStyles.selectedMenuColor.withOpacity(0.1),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }

  Widget _buildContent() {
    final quoteWidget = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
      child: Text(
        '"Education is the most powerful weapon to change the world." – Nelson Mandela',
        style: TextStyle(
          fontStyle: FontStyle.italic,
          fontSize: 18,
          color: CommonStyles.selectedMenuColor.withOpacity(0.7),
          shadows: [
            Shadow(
              offset: const Offset(0.5, 0.5),
              blurRadius: 2,
              color: CommonStyles.selectedMenuColor.withOpacity(0.3),
            ),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );

    switch (selectedMenu) {
      case 'Record':
        return Column(
          children: [quoteWidget, const Expanded(child: RecordPage())],
        );
      case 'Modul':
        return Column(
          children: [quoteWidget, const Expanded(child: ModulPage())],
        );
      case 'Report':
        return Column(
          children: [quoteWidget, const Expanded(child: ReportPage())],
        );
      case 'News':
        return Column(
          children: [quoteWidget, const Expanded(child: NewsAdminPage())],
        );
      case 'Visitor Stats':
        return Column(
          children: [
            quoteWidget,
            Expanded(
              child: VisitorStatsPieChart(
                apiUrl: ApiHelper.getUrl('get_visitor_stats.php'),
              ),
            ),
          ],
        );
      case 'Home':
      default:
        return Column(
          children: [
            quoteWidget,
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Card(
                        elevation: 6,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        shadowColor:
                        CommonStyles.unselectedMenuColor.withOpacity(0.3),
                        margin: const EdgeInsets.all(8),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: RegistrationPieChart(
                            apiUrl: ApiHelper.getUrl('dashboardpercent.php'),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Card(
                        elevation: 6,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        shadowColor:
                        CommonStyles.unselectedMenuColor.withOpacity(0.3),
                        margin: const EdgeInsets.all(8),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: VisitorCountCard(
                            apiUrl: ApiHelper.getUrl('get_visitor_stats.php'),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: CommonStyles.appBarBackgroundColor,
        elevation: 5,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            RichText(
              text: const TextSpan(
                text: 'Alpha Kidz ',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: Colors.white,
                ),
                children: [
                  TextSpan(
                    text: 'Admin',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFFD54F),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.school, color: Colors.white),
          ],
        ),
        centerTitle: true,
      ),
      drawer: Drawer(
        backgroundColor: CommonStyles.drawerBackgroundColor,
        child: SafeArea(
          child: Column(
            children: [
              UserAccountsDrawerHeader(
                decoration: BoxDecoration(
                  gradient: CommonStyles.drawerHeaderGradient,
                ),
                accountName: Text(
                  widget.username,
                  style: CommonStyles.drawerAccountNameStyle,
                ),
                accountEmail: Text(
                  'admin@alphakidz.com',
                  style: CommonStyles.drawerAccountEmailStyle,
                ),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.grey,
                  child: Text(
                    widget.username.isNotEmpty
                        ? widget.username[0].toUpperCase()
                        : 'A',
                    style: CommonStyles.drawerUsernameLetterStyle,
                  ),
                ),
              ),
              _buildMenuItem('Home', Icons.home_outlined),
              _buildMenuItem('Record', Icons.folder_open_outlined),
              _buildMenuItem('Modul', Icons.upload_file_outlined),
              _buildMenuItem('Report', Icons.bar_chart_outlined),
              _buildMenuItem('News', Icons.newspaper_outlined),
              const Spacer(),
              ListTile(
                leading: Icon(Icons.logout, color: CommonStyles.selectedMenuColor),
                title: Text(
                  'Logout',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: CommonStyles.selectedMenuColor,
                    fontSize: 16,
                  ),
                ),
                onTap: _logout,
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
      body: _buildContent(),
    );
  }
}

// ... Rest of your classes unchanged ...

class RegistrationPieChart extends StatefulWidget {
  final String apiUrl;

  const RegistrationPieChart({super.key, required this.apiUrl});

  @override
  State<RegistrationPieChart> createState() => _RegistrationPieChartState();
}

class _RegistrationPieChartState extends State<RegistrationPieChart> {
  bool isLoading = true;
  String? errorMessage;
  Map<String, double> dataMap = {};

  @override
  void initState() {
    super.initState();
    fetchRegistrationData();
  }

  Future<void> fetchRegistrationData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await http.get(Uri.parse(widget.apiUrl));

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        if (jsonResponse['success'] == true) {
          final data = jsonResponse['data'];
          final parentPercent = (data['parent']['percent'] as num).toDouble();
          final childPercent = (data['child']['percent'] as num).toDouble();

          setState(() {
            dataMap = {"Parents": parentPercent, "Children": childPercent};
            isLoading = false;
          });
        } else {
          setState(() {
            errorMessage = "API returned unsuccessful status.";
            isLoading = false;
          });
        }
      } else {
        setState(() {
          errorMessage = "Failed to fetch data: ${response.statusCode}";
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = "Error fetching data: $e";
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(errorMessage!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: fetchRegistrationData,
              child: const Text("Retry"),
            ),
          ],
        ),
      );
    }

    if (dataMap.isEmpty) {
      return const Center(child: Text("No data available"));
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          const Text(
            "Parent vs Children",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          PieChart(
            dataMap: dataMap,
            animationDuration: const Duration(milliseconds: 800),
            chartLegendSpacing: 32,
            chartRadius: MediaQuery.of(context).size.width / 3,
            colorList: const [Colors.blue, Colors.orange],
            initialAngleInDegree: 0,
            chartType: ChartType.disc,
            ringStrokeWidth: 32,
            legendOptions: const LegendOptions(
              showLegends: true,
              legendPosition: LegendPosition.right,
              legendTextStyle: TextStyle(fontWeight: FontWeight.bold),
            ),
            chartValuesOptions: const ChartValuesOptions(
              showChartValueBackground: true,
              showChartValues: true,
              showChartValuesInPercentage: true,
              showChartValuesOutside: false,
            ),
          ),
        ],
      ),
    );
  }
}

class VisitorCountCard extends StatefulWidget {
  final String apiUrl;

  const VisitorCountCard({super.key, required this.apiUrl});

  @override
  State<VisitorCountCard> createState() => _VisitorCountCardState();
}

class _VisitorCountCardState extends State<VisitorCountCard> {
  bool isLoading = true;
  String? errorMessage;
  int visitorCount = 0;

  @override
  void initState() {
    super.initState();
    fetchVisitorCount();
  }

  Future<void> fetchVisitorCount() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await http.get(Uri.parse(widget.apiUrl));

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        if (jsonResponse['status'] == 'success' &&
            jsonResponse['data'] != null) {
          final data = jsonResponse['data'];
          final visitor = data['visitor'] ?? 0;

          setState(() {
            visitorCount =
            visitor is int ? visitor : int.tryParse(visitor.toString()) ?? 0;
            isLoading = false;
          });
        } else {
          setState(() {
            errorMessage =
            "API returned unsuccessful status or missing visitor count.";
            isLoading = false;
          });
        }
      } else {
        setState(() {
          errorMessage = "Failed to fetch data: ${response.statusCode}";
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = "Error fetching data: $e";
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(errorMessage!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: fetchVisitorCount,
              child: const Text("Retry"),
            ),
          ],
        ),
      );
    }

    return Center(
      child: Card(
        color: Colors.lightBlue[50],
        margin: const EdgeInsets.all(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Total Visitors",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text(
                visitorCount.toString(),
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class VisitorStatsPieChart extends StatefulWidget {
  final String apiUrl;

  const VisitorStatsPieChart({super.key, required this.apiUrl});

  @override
  State<VisitorStatsPieChart> createState() => _VisitorStatsPieChartState();
}

class _VisitorStatsPieChartState extends State<VisitorStatsPieChart> {
  bool isLoading = true;
  String? errorMessage;
  Map<String, double> dataMap = {};

  @override
  void initState() {
    super.initState();
    fetchVisitorStats();
  }

  Future<void> fetchVisitorStats() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await http.get(Uri.parse(widget.apiUrl));

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        if (jsonResponse['success'] == true) {
          final data = jsonResponse['data'];
          final desktop = (data['desktop'] as num).toDouble();
          final mobile = (data['mobile'] as num).toDouble();
          final tablet = (data['tablet'] as num).toDouble();

          setState(() {
            dataMap = {
              "Desktop": desktop,
              "Mobile": mobile,
              "Tablet": tablet,
            };
            isLoading = false;
          });
        } else {
          setState(() {
            errorMessage = "API returned unsuccessful status.";
            isLoading = false;
          });
        }
      } else {
        setState(() {
          errorMessage = "Failed to fetch data: ${response.statusCode}";
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = "Error fetching data: $e";
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(errorMessage!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: fetchVisitorStats,
              child: const Text("Retry"),
            ),
          ],
        ),
      );
    }

    if (dataMap.isEmpty) {
      return const Center(child: Text("No data available"));
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          const Text(
            "Visitor Stats",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          PieChart(
            dataMap: dataMap,
            animationDuration: const Duration(milliseconds: 800),
            chartLegendSpacing: 32,
            chartRadius: MediaQuery.of(context).size.width / 3,
            colorList: const [Colors.green, Colors.purple, Colors.red],
            initialAngleInDegree: 0,
            chartType: ChartType.disc,
            ringStrokeWidth: 32,
            legendOptions: const LegendOptions(
              showLegends: true,
              legendPosition: LegendPosition.right,
              legendTextStyle: TextStyle(fontWeight: FontWeight.bold),
            ),
            chartValuesOptions: const ChartValuesOptions(
              showChartValueBackground: true,
              showChartValues: true,
              showChartValuesInPercentage: true,
              showChartValuesOutside: false,
            ),
          ),
        ],
      ),
    );
  }
}
