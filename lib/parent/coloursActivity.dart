import 'package:flutter/material.dart';
import 'package:alphakidz/parent/camera/camera_activity.dart';
import 'colours.dart';
import 'package:alphakidz/services/record_activity.dart';

class ColoursActivityPage extends StatefulWidget {
  final String parentID;
  final String childID;
  final String childName;

  const ColoursActivityPage({
    super.key,
    required this.parentID,
    required this.childID,
    required this.childName,
  });

  @override
  State<ColoursActivityPage> createState() => _ColoursActivityPageState();
}

class _ColoursActivityPageState extends State<ColoursActivityPage> {
  final List<String> colors = const [
    'Black',
    'Blue',
    'Brown',
    'Green',
    'Orange',
    'Pink',
    'Red',
    'White',
    'Yellow',



  ];

  @override
  void initState() {
    super.initState();
    recordActivity(
      action: 'access',
      page: 'coloursactivitypage',
      childID: widget.childID,
    );
  }

  @override
  void dispose() {
    recordActivity(
      action: 'exited',
      page: 'coloursactivitypage',
      childID: widget.childID,
    );
    super.dispose();
  }

  void _navigateBackToColours(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ColoursPage(
          parentID: widget.parentID,
          childID: widget.childID,
          childName: widget.childName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => _navigateBackToColours(context),
        ),
        title: Row(
          children: const [
            Icon(Icons.color_lens, color: Colors.white),
            SizedBox(width: 8),
            Text(
              "Colours Activity",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Please click a color to recognize it',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: Colors.black87),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                itemCount: colors.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.5,
                ),
                itemBuilder: (context, index) {
                  final colorName = colors[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CameraActivity(
                            modelPath: 'assets/models/model_color.tflite',
                            labelsPath: 'assets/models/labels_color.txt',
                            targets: [colorName],
                          ),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.teal.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.teal.shade700),
                      ),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        colorName,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal.shade900,
                        ),
                      ),
                    ),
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
