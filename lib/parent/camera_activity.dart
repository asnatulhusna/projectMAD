import 'dart:async';
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import 'dart:io';

Future<Map<String, dynamic>> _analyzeImageInBackground(
  Map<String, dynamic> params,
) async {
  final filePath = params['filePath'] as String;
  final interpreterAddress = params['interpreterAddress'] as int;
  final labels = params['labels'] as List<String>;
  final inputSize = params['inputSize'] as int;

  final imageBytes = await File(filePath).readAsBytes();
  final img.Image? image = img.decodeImage(imageBytes);
  if (image == null) {
    return {};
  }

  final resizedImage = img.copyResize(
    image,
    width: inputSize,
    height: inputSize,
  );
  var imageBuffer = Float32List(1 * inputSize * inputSize * 3);
  var bufferIndex = 0;
  for (var y = 0; y < inputSize; y++) {
    for (var x = 0; x < inputSize; x++) {
      var pixel = resizedImage.getPixel(x, y);
      imageBuffer[bufferIndex++] = pixel.r / 255.0;
      imageBuffer[bufferIndex++] = pixel.g / 255.0;
      imageBuffer[bufferIndex++] = pixel.b / 255.0;
    }
  }

  final interpreter = Interpreter.fromAddress(interpreterAddress);
  final input = imageBuffer.reshape([1, inputSize, inputSize, 3]);
  final output = [List<double>.filled(labels.length, 0.0)];
  interpreter.run(input, output);

  final results = output[0];
  double maxScore = 0.0;
  int maxIndex = 0;
  for (int i = 0; i < results.length; i++) {
    if (results[i] > maxScore) {
      maxScore = results[i];
      maxIndex = i;
    }
  }

  return {'label': labels[maxIndex], 'confidence': maxScore};
}

class CameraActivity extends StatefulWidget {
  final String modelPath;
  final String labelsPath;
  final List<String> targets;

  const CameraActivity({
    Key? key,
    required this.modelPath,
    required this.labelsPath,
    required this.targets,
  }) : super(key: key);

  @override
  _CameraActivityState createState() => _CameraActivityState();
}

class _CameraActivityState extends State<CameraActivity> {
  CameraController? _cameraController;
  Interpreter? _interpreter;
  List<String>? _labels;
  int? _inputSize;
  bool _isAnalyzing = false;
  FlutterTts flutterTts = FlutterTts();
  int _currentTargetIndex = 0;
  String? _currentRecognition;
  Future<void>? _initFuture;

  @override
  void initState() {
    super.initState();
    _initFuture = _initializeAsync();
  }

  Future<void> _initializeAsync() async {
    await loadModel();
    await initCamera();
    initTts();
  }

  void initTts() async {
    await flutterTts.awaitSpeakCompletion(true);
    speakCurrentTarget();
  }

  void speakCurrentTarget() {
    if (widget.targets.isNotEmpty) {
      flutterTts.speak('Find the ${widget.targets[_currentTargetIndex]}');
    }
  }

  Future<void> initCamera() async {
    final cameras = await availableCameras();
    _cameraController = CameraController(
      cameras[0],
      ResolutionPreset.high,
      enableAudio: false,
    );
    await _cameraController!.initialize();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> loadModel() async {
    try {
      final labelsData = await rootBundle.loadString(widget.labelsPath);
      _labels =
          labelsData
              .split(RegExp(r'\r?\n'))
              .map((label) => label.split(' ').sublist(1).join(' '))
              .where((label) => label.isNotEmpty)
              .toList();
      print('Labels loaded: ${_labels?.length}');
      print('Labels: $_labels');

      _interpreter = await Interpreter.fromAsset(widget.modelPath);
      _inputSize = _interpreter!.getInputTensor(0).shape[1];
    } catch (e) {
      print('Failed to load model: $e');
      rethrow;
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _interpreter?.close();
    super.dispose();
  }

  Future<void> _captureAndAnalyze() async {
    if (_cameraController == null ||
        !_cameraController!.value.isInitialized ||
        _interpreter == null ||
        _isAnalyzing) {
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _currentRecognition = 'Analyzing...';
    });

    try {
      final imageFile = await _cameraController!.takePicture();

      final params = {
        'filePath': imageFile.path,
        'interpreterAddress': _interpreter!.address,
        'labels': _labels!,
        'inputSize': _inputSize!,
      };
      final result = await compute(_analyzeImageInBackground, params);

      if (result.isNotEmpty && mounted) {
        final label = result['label'] as String;
        final confidence = result['confidence'] as double;

        final isCorrect =
            label.toLowerCase() ==
                widget.targets[_currentTargetIndex].toLowerCase() &&
            confidence > 0.85;

        if (isCorrect) {
          setState(() {
            _currentRecognition =
                "$label (${(confidence * 100).toStringAsFixed(0)}%)";
          });
          _handleCorrectGuess();
        } else {
          setState(() {
            _currentRecognition =
                'Please try again. This is not the ${widget.targets[_currentTargetIndex]}';
          });
          await flutterTts.speak(
            "Please try again. This is not the ${widget.targets[_currentTargetIndex]}",
          );
        }
      }
    } catch (e) {
      print("Failed to capture and analyze image: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
        });
      }
    }
  }

  void _handleCorrectGuess() async {
    if (!mounted) return;

    await flutterTts.speak(
      'Correct! You found the ${widget.targets[_currentTargetIndex]}',
    );

    if (_currentTargetIndex == widget.targets.length - 1) {
      await flutterTts.speak('Great job! You finished the activity.');
      Future.delayed(const Duration(seconds: 1), () => Navigator.pop(context));
    } else {
      setState(() {
        _currentTargetIndex++;
      });
      Future.delayed(
        const Duration(milliseconds: 500),
        () => speakCurrentTarget(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: Center(
              child: Text(
                'Error initializing camera or model: ${snapshot.error}',
              ),
            ),
          );
        }

        if (_cameraController == null ||
            !_cameraController!.value.isInitialized) {
          return const Scaffold(
            body: Center(child: Text('Camera not available')),
          );
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Find the Object')),
          body: Stack(
            children: [
              CameraPreview(_cameraController!),
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Find this: ${widget.targets[_currentTargetIndex]}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _currentRecognition ??
                            'Point at the object and capture',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _isAnalyzing ? null : _captureAndAnalyze,
                        child:
                            _isAnalyzing
                                ? const CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                )
                                : const Text('Capture'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 40,
                            vertical: 15,
                          ),
                          textStyle: const TextStyle(fontSize: 18),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
