import 'package:flutter/material.dart';

class CameraActivity extends StatelessWidget {
  const CameraActivity({
    Key? key,
    required this.modelPath,
    required this.labelsPath,
    required this.targets,
  }) : super(key: key);

  final String modelPath;
  final String labelsPath;
  final List<String> targets;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Camera Activity')),
      body: const Center(
        child: Text('Camera activity is not supported on web.'),
      ),
    );
  }
}
