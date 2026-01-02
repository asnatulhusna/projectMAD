import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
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
  static final Map<String, String> _numberWords = {
    'zero': '0', 'one': '1', 'two': '2', 'three': '3', 'four': '4',
    'five': '5', 'six': '6', 'seven': '7', 'eight': '8', 'nine': '9',
    'ten': '10', 'eleven': '11', 'twelve': '12', 'thirteen': '13',
    'fourteen': '14', 'fifteen': '15', 'sixteen': '16', 'seventeen': '17',
    'eighteen': '18', 'nineteen': '19', 'twenty': '20',
    '0': '0', '1': '1', '2': '2', '3': '3', '4': '4',
    '5': '5', '6': '6', '7': '7', '8': '8', '9': '9',
    '10': '10', '11': '11', '12': '12', '13': '13',
    '14': '14', '15': '15', '16': '16', '17': '17',
    '18': '18', '19': '19', '20': '20',
  };

  bool _isListening = false;
  String _recognizedText = '';
  bool? _isCorrect;
  bool _speechEnabled = false;
  bool _isHolding = false;
  String? _expectedNumber;

  @override
  void initState() {
    super.initState();
    recordActivity(
      action: 'access',
      page: 'numbersquiz',
      childID: widget.childID,
    );
    _initSpeech();
    _expectedNumber = _normalizeNumber(widget.word.toLowerCase().trim());
  }

  @override
  void dispose() {
    recordActivity(
      action: 'exited',
      page: 'numbersquiz',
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

  String? _normalizeNumber(String input) {
    if (_numberWords.containsKey(input)) {
      return _numberWords[input];
    }

    for (var entry in _numberWords.entries) {
      if (input.contains(entry.key)) {
        return entry.value;
      }
    }

    return null;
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
      if (mounted) {
        _showErrorDialog('Error starting speech recognition');
        setState(() {
          _isListening = false;
          _isHolding = false;
        });
      }
    }
  }

  void _stopListening() async {
    setState(() => _isHolding = false);
    await _speech.stop();
    setState(() => _isListening = false);

    if (_recognizedText.isNotEmpty) {
      _checkAnswer();
    }
  }

  void _checkAnswer() {
    if (_recognizedText.isEmpty || _expectedNumber == null) return;

    String cleanedRecognized = _recognizedText.toLowerCase().trim();
    String? normalizedRecognized = _normalizeNumber(cleanedRecognized);

    bool isCorrect = normalizedRecognized == _expectedNumber;

    if (mounted) {
      setState(() => _isCorrect = isCorrect);

      if (isCorrect) {
        _showSuccessDialog();
      } else {
        _showTryAgainMessage();
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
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
                  Navigator.pop(context);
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

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Identify the Number'),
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

class NumbersQuizPage extends StatefulWidget {
  final String parentID;
  final String childID;
  final String childName;

  const NumbersQuizPage({
    super.key,
    required this.parentID,
    required this.childID,
    required this.childName,
  });

  @override
  State<NumbersQuizPage> createState() => _NumbersQuizPageState();
}

class _NumbersQuizPageState extends State<NumbersQuizPage> {
  static const List<Map<String, String>> items = [
    {'word': 'one', 'image': 'assets/images/1.png'},
    {'word': 'two', 'image': 'assets/images/2.png'},
    {'word': 'three', 'image': 'assets/images/3.png'},
    {'word': 'four', 'image': 'assets/images/4.png'},
    {'word': 'five', 'image': 'assets/images/5.png'},
    {'word': 'six', 'image': 'assets/images/6.png'},
    {'word': 'seven', 'image': 'assets/images/7.png'},
    {'word': 'eight', 'image': 'assets/images/8.png'},
    {'word': 'nine', 'image': 'assets/images/9.png'},
    {'word': 'ten', 'image': 'assets/images/10.png'},
  ];

  @override
  void initState() {
    super.initState();
    recordActivity(
      action: 'access',
      page: 'numbersquizpage',
      childID: widget.childID,
    );
  }

  @override
  void dispose() {
    recordActivity(
      action: 'exited',
      page: 'numbersquizpage',
      childID: widget.childID,
    );
    super.dispose();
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
            recordActivity(
              action: 'select_number',
              page: 'numbersquizpage',
              childID: widget.childID,
            );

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Numbers Quiz"),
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
                        '"Learning numbers is fun!"',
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
                        'Tap an image and speak the number',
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
}
