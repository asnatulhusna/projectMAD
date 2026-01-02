import 'package:flutter/material.dart';
import 'package:alphakidz/parent/camera/camera_activity.dart';
import 'alphabet.dart';
import 'package:alphakidz/services/record_activity.dart';

class AlphabetActivityPage extends StatefulWidget {
  final String parentID;
  final String childID;
  final String childName;

  const AlphabetActivityPage({
    super.key,
    required this.parentID,
    required this.childID,
    required this.childName,
  });

  @override
  State<AlphabetActivityPage> createState() => _AlphabetActivityPageState();
}

class _AlphabetActivityPageState extends State<AlphabetActivityPage> {
  final List<String> items = const [
    'Book',
    'Bottle',
    'Scissor',
    'Cup',
    'Pencil',
    'Spoon',
    'Chair',
    'Shoe',
    'Ball',
    'Toothbrush',
  ];

  @override
  void initState() {
    super.initState();
    recordActivity(
      action: 'access',
      page: 'alphabetactivitypage',
      childID: widget.childID,
    );
  }

  @override
  void dispose() {
    recordActivity(
      action: 'exited',
      page: 'alphabetactivitypage',
      childID: widget.childID,
    );
    super.dispose();
  }

  void _navigateBackToAlphabet(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => AlphabetPage(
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
        backgroundColor: Colors.deepPurple,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => _navigateBackToAlphabet(context),
        ),
        title: Row(
          children: const [
            Icon(Icons.extension, color: Colors.white),
            SizedBox(width: 8),
            Text(
              "Alphabet Activity",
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
              'Please click the word to recognize it',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: Colors.black87),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                itemCount: items.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.5,
                ),
                itemBuilder: (context, index) {
                  final word = items[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CameraActivity(
                            modelPath: 'assets/models/model_unquant.tflite',
                            labelsPath: 'assets/models/labels.txt',
                            targets: [word],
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
                        word,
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
