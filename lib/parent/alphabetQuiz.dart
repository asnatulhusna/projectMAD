import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'alphabet.dart';
import 'package:alphakidz/services/record_activity.dart';

class AudioRecognitionPage extends StatefulWidget {
  final String word;
  final String imagePath;
  final String parentID;
  final String childID;
  final String childName;

  const AudioRecognitionPage({
    super.key,
    required this.word,
    required this.imagePath,
    required this.parentID,
    required this.childID,
    required this.childName,
  });

  @override
  State<AudioRecognitionPage> createState() => _AudioRecognitionPageState();
}

class _AudioRecognitionPageState extends State<AudioRecognitionPage> {
  static final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String _recognizedText = '';
  bool? _isCorrect;
  bool _speechEnabled = false;
  bool _isHolding = false;

  @override
  void initState() {
    super.initState();

    // Debug prints to verify parameters received
    print('AudioRecognitionPage: parentID=${widget.parentID}');
    print('AudioRecognitionPage: childID=${widget.childID}');
    print('AudioRecognitionPage: childName=${widget.childName}');

    recordActivity(
      action: 'access',
      page: 'alphabetquiz',
      childID: widget.childID,
    );
    _initSpeech();
  }

  @override
  void dispose() {
    recordActivity(
      action: 'exited',
      page: 'alphabetquiz',
      childID: widget.childID,
    );
    super.dispose();
  }

  void _initSpeech() async {
    if (_speech.isAvailable) {
      _speechEnabled = true;
      if (mounted) setState(() {});
      return;
    }

    try {
      _speechEnabled = await _speech.initialize(
        onStatus: (status) {
          if (status == 'done' && mounted) {
            setState(() => _isListening = false);
            if (_recognizedText.isNotEmpty) {
              _checkAnswer();
            }
          }
        },
        onError: (errorNotification) {
          if (mounted) {
            setState(() => _isListening = false);
            _showErrorDialog(errorNotification.errorMsg);
          }
        },
      );
      if (mounted) setState(() {});
    } catch (e) {
      if (mounted) _showErrorDialog('Error initializing speech recognition');
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _startListening() async {
    if (!_speechEnabled) {
      _showErrorDialog('Speech recognition is not available on this device');
      return;
    }

    if (_isListening) return;

    setState(() {
      _isListening = true;
      _isHolding = true;
      _recognizedText = '';
      _isCorrect = null;
    });

    try {
      await _speech.listen(
        onResult: (result) {
          if (mounted) {
            setState(() {
              _recognizedText = result.recognizedWords;
            });
            if (result.finalResult) {
              _checkAnswer();
            }
          }
        },
        listenFor: const Duration(seconds: 10),
        pauseFor: const Duration(seconds: 2),
        partialResults: true,
        cancelOnError: true,
        listenMode: stt.ListenMode.confirmation,
      );
    } catch (e) {
      _showErrorDialog('Error starting speech recognition');
      setState(() {
        _isListening = false;
        _isHolding = false;
      });
    }
  }

  void _stopListening() async {
    print('Stopping listening...'); // Debug print
    setState(() => _isHolding = false);
    await _speech.stop();
    setState(() => _isListening = false);

    if (_recognizedText.isNotEmpty) {
      _checkAnswer();
    }
  }

  void _checkAnswer() {
    if (_recognizedText.isEmpty) return;

    String cleanedRecognized = _recognizedText.toLowerCase().trim();
    String cleanedCorrect = widget.word.toLowerCase().trim();

    print(
      'Comparing: "$cleanedRecognized" with correct answer: "$cleanedCorrect"',
    );

    bool isCorrect = cleanedRecognized.contains(cleanedCorrect);
    print('Match result: $isCorrect');

    setState(() => _isCorrect = isCorrect);

    if (isCorrect) {
      _showSuccessDialog();
    } else {
      _showTryAgainMessage();
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.teal.withOpacity(0.2),
                spreadRadius: 2,
                blurRadius: 8,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.celebration, color: Colors.teal, size: 60),
              const SizedBox(height: 16),
              const Text(
                'Excellent! 🎉',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'You correctly identified\n"${widget.word}"!',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, color: Colors.black87),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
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
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text(
                  'Continue',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTryAgainMessage() {
    String message;

    if (_recognizedText.isEmpty) {
      message = 'I couldn\'t hear that clearly. Please try speaking again.';
    } else {
      message =
      'I heard "${_recognizedText.toLowerCase().trim()}". Please try again.';
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.refresh,
                color: Colors.redAccent,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.redAccent,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(10),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Identify the Object'),
        backgroundColor: Colors.teal,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!_speechEnabled)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    'Speech recognition is not available.\nPlease check app permissions in your device settings.',
                    style: TextStyle(color: Colors.red.shade700, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                ),
              Image.asset(
                widget.imagePath,
                height: 200,
                width: 200,
                fit: BoxFit.contain,
                cacheWidth: 400,
                cacheHeight: 400,
                filterQuality: FilterQuality.medium,
              ),
              const SizedBox(height: 20),
              Text(
                _isListening
                    ? 'Listening...'
                    : _recognizedText.isEmpty
                    ? 'Press and hold the microphone to speak'
                    : 'You said: "$_recognizedText"',
                style: TextStyle(
                  fontSize: 18,
                  color: _isListening ? Colors.teal : Colors.black87,
                  fontWeight:
                  _isListening ? FontWeight.bold : FontWeight.normal,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              RepaintBoundary(
                child: GestureDetector(
                  onTapDown: (_) => _startListening(),
                  onTapUp: (_) => _stopListening(),
                  onTapCancel: () => _stopListening(),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    transform:
                    Matrix4.identity()..scale(_isHolding ? 1.1 : 1.0),
                    child: Container(
                      height: 80,
                      width: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _speechEnabled
                            ? (_isHolding ? Colors.redAccent : Colors.teal)
                            : Colors.grey,
                        boxShadow: [
                          if (!_isHolding)
                            BoxShadow(
                              color: Colors.teal.withOpacity(0.3),
                              spreadRadius: 2,
                              blurRadius: 4,
                            ),
                        ],
                      ),
                      child: Icon(
                        _isHolding ? Icons.mic : Icons.mic_none,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Modified AlphabetQuizPage to StatefulWidget with debug prints ---

class AlphabetQuizPage extends StatefulWidget {
  final String parentID;
  final String childID;
  final String childName;

  const AlphabetQuizPage({
    super.key,
    required this.parentID,
    required this.childID,
    required this.childName,
  });

  @override
  State<AlphabetQuizPage> createState() => _AlphabetQuizPageState();
}

class _AlphabetQuizPageState extends State<AlphabetQuizPage> {
  static const List<Map<String, String>> items = [
    {'word': 'book', 'image': 'assets/images/book.png'},
    {'word': 'cup', 'image': 'assets/images/cup.png'},
    {'word': 'pencil', 'image': 'assets/images/pencil.png'},
    {'word': 'spoon', 'image': 'assets/images/spoon.png'},
    {'word': 'key', 'image': 'assets/images/key.png'},
    {'word': 'door', 'image': 'assets/images/door.png'},
    {'word': 'paper', 'image': 'assets/images/paper.png'},
    {'word': 'zipper', 'image': 'assets/images/zipper.png'},
    {'word': 'bell', 'image': 'assets/images/bell.png'},
    {'word': 'ball', 'image': 'assets/images/ball.png'},
  ];

  @override
  void initState() {
    super.initState();

    // Debug print parameters
    print('AlphabetQuizPage: parentID=${widget.parentID}');
    print('AlphabetQuizPage: childID=${widget.childID}');
    print('AlphabetQuizPage: childName=${widget.childName}');

    recordActivity(
      action: 'access',
      page: 'alphabetquizpage',
      childID: widget.childID,
    );
  }

  @override
  void dispose() {
    recordActivity(
      action: 'exited',
      page: 'alphabetquizpage',
      childID: widget.childID,
    );

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Alphabet Quiz"),
        backgroundColor: Colors.teal,
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.teal.withOpacity(0.1),
                        spreadRadius: 2,
                        blurRadius: 5,
                      ),
                    ],
                  ),
                  child: Column(
                    children: const [
                      Text(
                        '"Learning is fun when we play and explore!"',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontStyle: FontStyle.italic,
                          color: Colors.teal,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Tap an image and speak its name',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14, color: Colors.black87),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.85,
                ),
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    if (index >= items.length) return null;
                    final item = items[index];
                    return _buildGridItem(context, item);
                  },
                  childCount: items.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridItem(BuildContext context, Map<String, String> item) {
    return RepaintBoundary(
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.teal.shade200),
        ),
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AudioRecognitionPage(
                  word: item['word']!,
                  imagePath: item['image']!,
                  parentID: widget.parentID,
                  childID: widget.childID,
                  childName: widget.childName,
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Image.asset(
                    item['image']!,
                    fit: BoxFit.contain,
                    cacheWidth: 300,
                    cacheHeight: 300,
                    filterQuality: FilterQuality.medium,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade50,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'Tap to speak',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.teal,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
