import 'dart:io';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import 'alphabet.dart'; // Navigate back to this page
import 'package:alphakidz/api_helper.dart';
import 'package:alphakidz/services/record_activity.dart';

class AlphabetLessonPage extends StatefulWidget {
  final String parentID;
  final String childID;
  final String childName;

  const AlphabetLessonPage({
    super.key,
    required this.parentID,
    required this.childID,
    required this.childName,
  });

  @override
  State<AlphabetLessonPage> createState() => _AlphabetLessonPageState();
}

class _AlphabetLessonPageState extends State<AlphabetLessonPage> {
  final List<String> letters = List.generate(26, (i) => String.fromCharCode(65 + i));
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  String? _currentlyPlayingLetter;

  final Map<String, String> imagePaths = {
    for (var i = 0; i < 26; i++)
      String.fromCharCode(65 + i): 'assets/alphabet/${String.fromCharCode(65 + i)}.jpg',
  };

  @override
  void initState() {
    super.initState();
    recordActivity(
      action: 'access',
      page: 'alphabetlessonpage',
      childID: widget.childID,
    );
  }

  @override
  void dispose() {
    recordActivity(
      action: 'exited',
      page: 'alphabetlessonpage',
      childID: widget.childID,
    );
    _player.stop();
    _player.dispose();
    super.dispose();
  }

  Future<void> _playAudio(String letter) async {
    final audioUrl = Uri.parse(ApiHelper.getUrl('audio.php?letter=$letter'));
    print("🔊 Fetching audio from: $audioUrl");

    try {
      setState(() {
        _isPlaying = true;
        _currentlyPlayingLetter = letter;
      });

      final response = await http.get(audioUrl);

      if (response.statusCode == 200) {
        final tempDir = await getTemporaryDirectory();
        final filePath = '${tempDir.path}/$letter.mp3';
        final audioFile = File(filePath);
        await audioFile.writeAsBytes(response.bodyBytes);

        print("✅ Audio saved at: $filePath");
        await _player.stop(); // stop any currently playing audio
        await _player.play(DeviceFileSource(filePath));
      } else {
        print("❌ Failed to load audio. Status: ${response.statusCode}");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Audio not available for $letter")),
        );
      }
    } catch (e) {
      print("❌ Exception while playing audio: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error playing audio for $letter")),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _currentlyPlayingLetter = null;
        });
      }
    }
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
        title: const Row(
          children: [
            Icon(Icons.menu_book, color: Colors.white),
            SizedBox(width: 8),
            Text(
              "Alphabet Lesson",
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
        padding: const EdgeInsets.all(10),
        child: GridView.count(
          crossAxisCount: 3,          // still 3 columns
          mainAxisSpacing: 20,        // more spacing vertically
          crossAxisSpacing: 20,       // more spacing horizontally
          children: letters.map((letter) {
            final imagePath = imagePaths[letter] ?? '';

            return GestureDetector(
              onTap: () => _playAudio(letter),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      imagePath,
                      height: 150,     // increased size
                      width: 150,      // increased size
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.broken_image, size: 50, color: Colors.red),
                    ),
                  ),
                  if (_isPlaying && _currentlyPlayingLetter == letter)
                    Container(
                      height: 150,
                      width: 150,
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
