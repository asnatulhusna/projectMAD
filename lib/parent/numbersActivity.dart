import 'package:alphakidz/parent/camera/camera_activity.dart';
import 'package:flutter/material.dart';
import 'numbers.dart';
import 'package:alphakidz/services/record_activity.dart';


class NumbersActivityPage extends StatefulWidget {
  final String parentID;
  final String childID;
  final String childName;

  const NumbersActivityPage({
    super.key,
    required this.parentID,
    required this.childID,
    required this.childName,
  });

  @override
  State<NumbersActivityPage> createState() => _NumbersActivityPageState();
}

class _NumbersActivityPageState extends State<NumbersActivityPage> {
  final List<String> numbers = const [
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '10',
  ];

  @override
  void initState() {
    super.initState();

    print("🔢 [NumbersActivityPage] Received:");
    print("👨‍👩‍👧‍👦 parentID: ${widget.parentID}");
    print("🧒 childID: ${widget.childID}");
    print("📛 childName: ${widget.childName}");

    recordActivity(
      action: 'access',
      page: 'numbersactivitypage',
      childID: widget.childID,
    );
  }

  @override
  void dispose() {
    recordActivity(
      action: 'exited',
      page: 'numbersactivitypage',
      childID: widget.childID,
    );
    super.dispose();
  }

  void _navigateBackToNumbers(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => NumbersPage(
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
          onPressed: () => _navigateBackToNumbers(context),
        ),
        title: Row(
          children: const [
            Icon(Icons.format_list_numbered, color: Colors.white),
            SizedBox(width: 8),
            Text(
              "Numbers Activity",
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
              'Please click the number to recognize it',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: Colors.black87),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                itemCount: numbers.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.5,
                ),
                itemBuilder: (context, index) {
                  final number = numbers[index];
                  return GestureDetector(
                    onTap: () {
                      print("🎯 Selected number: $number");
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CameraActivity(
                            modelPath: 'assets/models/model_number.tflite',
                            labelsPath: 'assets/models/labels_number.txt',
                            targets: [number],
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
                        number,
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
