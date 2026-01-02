import 'dart:io';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:alphakidz/api_helper.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'numbers.dart';
import 'package:alphakidz/services/record_activity.dart';

class NumbersLessonPage extends StatefulWidget {
  final String parentID;
  final String childID;
  final String childName;

  const NumbersLessonPage({
    super.key,
    required this.parentID,
    required this.childID,
    required this.childName,
  });

  @override
  State<NumbersLessonPage> createState() => _NumbersLessonPageState();
}

class _NumbersLessonPageState extends State<NumbersLessonPage> {
  final List<String> numbers = List.generate(20, (i) => (i + 1).toString());
  final Map<String, String> numberImages = {
    for (int i = 1; i <= 20; i++) '$i': 'assets/numbers/$i.jpg',
  };

  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  String? _currentlyPlaying;

  @override
  void initState() {
    super.initState();

    // Debug info
    print("📚 [NumbersLessonPage] Received:");
    print("👨‍👩‍👧‍👦 parentID: ${widget.parentID}");
    print("🧒 childID: ${widget.childID}");
    print("📛 childName: ${widget.childName}");

    recordActivity(
      action: 'access',
      page: 'numberslessonpage',
      childID: widget.childID,
    );
  }

  Future<void> _playAudio(String number) async {
    print("🔊 Playing audio for number: $number");

    final url = Uri.parse(ApiHelper.getUrl('audio.php?number=$number'));

    try {
      setState(() {
        _isPlaying = true;
        _currentlyPlaying = number;
      });

      final response = await http.get(url);
      if (response.statusCode == 200) {
        final bytes = response.bodyBytes;

        final tempDir = await getTemporaryDirectory();
        final tempFile = File('${tempDir.path}/$number.mp3');
        await tempFile.writeAsBytes(bytes, flush: true);

        await _player.stop();
        await _player.play(DeviceFileSource(tempFile.path));
      } else {
        throw Exception("Failed to fetch audio");
      }
    } catch (e) {
      print("❌ Error playing audio for $number: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to play audio for $number")),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _currentlyPlaying = null;
        });
      }
    }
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
  void dispose() {
    recordActivity(
      action: 'exited',
      page: 'numberslessonpage',
      childID: widget.childID,
    );

    _player.stop();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => _navigateBackToNumbers(context),
        ),
        title: const Text(
          "Numbers Lesson",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: GridView.count(
          crossAxisCount: 3,
          mainAxisSpacing: 20,
          crossAxisSpacing: 20,
          children: numbers.map((number) {
            final imagePath = numberImages[number] ?? '';

            return GestureDetector(
              onTap: () => _playAudio(number),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      imagePath,
                      height: 100,
                      width: 100,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.broken_image, size: 50, color: Colors.red),
                    ),
                  ),
                  if (_isPlaying && _currentlyPlaying == number)
                    Container(
                      height: 100,
                      width: 100,
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
