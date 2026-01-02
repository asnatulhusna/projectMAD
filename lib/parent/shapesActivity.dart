import 'package:alphakidz/parent/camera/camera_activity.dart';
import 'package:flutter/material.dart';
import 'shapes.dart';
import 'package:alphakidz/services/record_activity.dart';

class ShapesActivityPage extends StatefulWidget {
  final String parentID;
  final String childID;
  final String childName;

  const ShapesActivityPage({
    super.key,
    required this.parentID,
    required this.childID,
    required this.childName,
  });

  @override
  State<ShapesActivityPage> createState() => _ShapesActivityPageState();
}

class _ShapesActivityPageState extends State<ShapesActivityPage> {
  final List<String> shapeNames = const [
    'Circle',
    'Square',
    'Rectangle',
    'Triangle',
    'Oval',
    'Cylinder',
    'Cone',
    'Octagon',
    'Star',
    'Diamond',
  ];

  @override
  void initState() {
    super.initState();
    print("📐 [ShapesActivityPage] Received:");
    print("👨‍👩‍👧‍👦 parentID: ${widget.parentID}");
    print("🧒 childID: ${widget.childID}");
    print("📛 childName: ${widget.childName}");

    recordActivity(
      action: 'access',
      page: 'shapesactivitypage',
      childID: widget.childID,
    );
  }

  @override
  void dispose() {
    recordActivity(
      action: 'exited',
      page: 'shapesactivitypage',
      childID: widget.childID,
    );
    super.dispose();
  }

  void _navigateBackToShapes(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ShapesPage(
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
        backgroundColor: Colors.orange,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => _navigateBackToShapes(context),
        ),
        title: Row(
          children: const [
            Icon(Icons.category, color: Colors.white),
            SizedBox(width: 8),
            Text(
              "Shapes Activity",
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
              'Please click the shape to recognize it',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: Colors.black87),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                itemCount: shapeNames.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.5,
                ),
                itemBuilder: (context, index) {
                  final shape = shapeNames[index];
                  return GestureDetector(
                    onTap: () {
                      print("🎯 Selected shape: $shape");
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CameraActivity(
                            modelPath: 'assets/models/model_shape.tflite',
                            labelsPath: 'assets/models/labels_shape.txt',
                            targets: [shape],
                          ),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.orange.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.orange.shade700),
                      ),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        shape,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange.shade900,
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
