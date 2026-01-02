import 'dart:io';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:alphakidz/api_helper.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'shapes.dart';
import 'package:alphakidz/services/record_activity.dart';

class ShapesLessonPage extends StatefulWidget {
  final String parentID;
  final String childID;
  final String childName;

  const ShapesLessonPage({
    super.key,
    required this.parentID,
    required this.childID,
    required this.childName,
  });

  @override
  State<ShapesLessonPage> createState() => _ShapesLessonPageState();
}

class _ShapesLessonPageState extends State<ShapesLessonPage> {
  final List<Map<String, String>> shapes = [
    {'name': 'Circle', 'image': 'assets/shapes/circle.jpg'},
    {'name': 'Square', 'image': 'assets/shapes/square.jpg'},
    {'name': 'Triangle', 'image': 'assets/shapes/triangle.jpg'},
    {'name': 'Rectangle', 'image': 'assets/shapes/rectangle.jpg'},
    {'name': 'Oval', 'image': 'assets/shapes/oval.jpg'},
    {'name': 'Rhombus', 'image': 'assets/shapes/rhombus.jpg'},
    {'name': 'Star', 'image': 'assets/shapes/star.jpg'},
    {'name': 'Hexagon', 'image': 'assets/shapes/hexagon.jpg'},
    {'name': 'Pentagon', 'image': 'assets/shapes/pentagon.jpg'},
    {'name': 'Heart', 'image': 'assets/shapes/heart.jpg'},
  ];

  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  String? _currentlyPlayingShape;

  @override
  void initState() {
    super.initState();

    // Debug info
    print("📚 [ShapesLessonPage] Received:");
    print("👨‍👩‍👧‍👦 parentID: ${widget.parentID}");
    print("🧒 childID: ${widget.childID}");
    print("📛 childName: ${widget.childName}");

    recordActivity(
      action: 'access',
      page: 'shapeslessonpage',
      childID: widget.childID,
    );
  }

  Future<void> _playAudio(String shape) async {
    print("🔊 Playing audio for shape: $shape");

    final url = Uri.parse(ApiHelper.getUrl('audio.php?shape=$shape'));

    try {
      setState(() {
        _isPlaying = true;
        _currentlyPlayingShape = shape;
      });

      final response = await http.get(url);
      if (response.statusCode == 200) {
        final bytes = response.bodyBytes;

        final tempDir = await getTemporaryDirectory();
        final tempFile = File('${tempDir.path}/$shape.mp3');
        await tempFile.writeAsBytes(bytes, flush: true);

        await _player.stop();
        await _player.play(DeviceFileSource(tempFile.path));
      } else {
        throw Exception("Failed to fetch audio");
      }
    } catch (e) {
      print("❌ Error playing audio for $shape: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to play audio for $shape")),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _currentlyPlayingShape = null;
        });
      }
    }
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
  void dispose() {
    recordActivity(
      action: 'exited',
      page: 'shapeslessonpage',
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
          onPressed: () => _navigateBackToShapes(context),
        ),
        title: const Text(
          "Shapes Lesson",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.count(
          crossAxisCount: 3,
          mainAxisSpacing: 20,
          crossAxisSpacing: 20,
          children: shapes.map((shape) {
            return GestureDetector(
              onTap: () => _playAudio(shape['name']!),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      shape['image']!,
                      fit: BoxFit.contain,
                      height: 100,
                      width: 100,
                      errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.broken_image, size: 50, color: Colors.red),
                    ),
                  ),
                  if (_isPlaying && _currentlyPlayingShape == shape['name'])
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
