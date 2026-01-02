import 'dart:io';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:alphakidz/api_helper.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'colours.dart';
import 'package:alphakidz/services/record_activity.dart';

class ColoursLessonPage extends StatefulWidget {
  final String parentID;
  final String childID;
  final String childName;

  const ColoursLessonPage({
    super.key,
    required this.parentID,
    required this.childID,
    required this.childName,
  });

  @override
  State<ColoursLessonPage> createState() => _ColoursLessonPageState();
}

class _ColoursLessonPageState extends State<ColoursLessonPage> {
  final List<String> colorNames = [
    'Red',
    'Blue',
    'Yellow',
    'Orange',
    'Black',
    'Pink',
    'Brown',
    'White',
    'Green',
  ];

  final Map<String, String> colorImages = {
    'Red': 'assets/colours/red.jpg',
    'Blue': 'assets/colours/blue.jpg',
    'Yellow': 'assets/colours/yellow.jpg',
    'Orange': 'assets/colours/orange.jpg',
    'Black': 'assets/colours/black.jpg',
    'Pink': 'assets/colours/pink.jpg',
    'Brown': 'assets/colours/brown.jpg',
    'White': 'assets/colours/white.jpg',
    'Green': 'assets/colours/green.jpg',
  };

  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  String? _currentlyPlayingColor;

  @override
  void initState() {
    super.initState();
    print("🎨 [ColoursLessonPage] parentID: ${widget.parentID}, childID: ${widget.childID}, childName: ${widget.childName}");

    recordActivity(
      action: 'access',
      page: 'colourslessonpage',
      childID: widget.childID,
    );
  }

  @override
  void dispose() {
    recordActivity(
      action: 'exited',
      page: 'colourslessonpage',
      childID: widget.childID,
    );

    _player.stop();
    _player.dispose();
    super.dispose();
  }

  Future<void> _playAudio(String color) async {
    print("🔊 Playing audio for colour: $color");
    final url = Uri.parse(ApiHelper.getUrl('audio.php?color=$color'));

    try {
      setState(() {
        _isPlaying = true;
        _currentlyPlayingColor = color;
      });

      final response = await http.get(url);
      if (response.statusCode == 200) {
        final bytes = response.bodyBytes;

        final tempDir = await getTemporaryDirectory();
        final tempFile = File('${tempDir.path}/$color.mp3');
        await tempFile.writeAsBytes(bytes, flush: true);

        await _player.stop();
        await _player.play(DeviceFileSource(tempFile.path));
      } else {
        throw Exception("Failed to fetch audio");
      }
    } catch (e) {
      print("❌ Error playing audio for $color: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to play audio for $color")),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _currentlyPlayingColor = null;
        });
      }
    }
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
        backgroundColor: Colors.deepPurple,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => _navigateBackToColours(context),
        ),
        title: const Text(
          "Colours Lesson",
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
          children: colorNames.map((color) {
            final imagePath = colorImages[color] ?? '';

            return GestureDetector(
              onTap: () => _playAudio(color),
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
                  if (_isPlaying && _currentlyPlayingColor == color)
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
