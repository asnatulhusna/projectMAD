import 'package:flutter/material.dart';
import 'numbersQuiz.dart';
import 'numbersActivity.dart';
import 'numbersLesson.dart';
import 'package:alphakidz/services/record_activity.dart';

class NumbersPage extends StatelessWidget {
  final String parentID;
  final String childID;
  final String childName;

  const NumbersPage({
    super.key,
    required this.parentID,
    required this.childID,
    required this.childName,
  });

  @override
  Widget build(BuildContext context) {
    return _NumbersPageWrapper(
      parentID: parentID,
      childID: childID,
      childName: childName,
      child: _NumbersPageContent(
        parentID: parentID,
        childID: childID,
        childName: childName,
      ),
    );
  }
}

/// Wrapper to handle lifecycle events for activity logging
class _NumbersPageWrapper extends StatefulWidget {
  final String parentID;
  final String childID;
  final String childName;
  final Widget child;

  const _NumbersPageWrapper({
    required this.parentID,
    required this.childID,
    required this.childName,
    required this.child,
  });

  @override
  State<_NumbersPageWrapper> createState() => _NumbersPageWrapperState();
}

class _NumbersPageWrapperState extends State<_NumbersPageWrapper>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    recordActivity(
      action: 'access',
      page: 'numberspage',
      childID: widget.childID,
    );
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    recordActivity(
      action: 'exited',
      page: 'numberspage',
      childID: widget.childID,
    );
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}

class _NumbersPageContent extends StatelessWidget {
  final String parentID;
  final String childID;
  final String childName;

  const _NumbersPageContent({
    required this.parentID,
    required this.childID,
    required this.childName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: const [
            Icon(Icons.format_list_numbered, color: Colors.white),
            SizedBox(width: 8),
            Text(
              'Numbers Learning',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          SizedBox.expand(
            child: Image.asset(
              'assets/background2.jpg',
              fit: BoxFit.cover,
              cacheWidth: 1080,
              filterQuality: FilterQuality.medium,
            ),
          ),
          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Let's learn the numbers!",
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),
                    Wrap(
                      spacing: 50,
                      runSpacing: 50,
                      alignment: WrapAlignment.center,
                      children: [
                        NumbersCircleButton(
                          title: 'Lesson',
                          icon: Icons.menu_book,
                          colors: [Colors.deepPurple, Colors.purpleAccent],
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => NumbersLessonPage(
                                  parentID: parentID,
                                  childID: childID,
                                  childName: childName,
                                ),
                              ),
                            );
                          },
                        ),
                        NumbersCircleButton(
                          title: 'Activity',
                          icon: Icons.create,
                          colors: [Colors.teal, Colors.tealAccent],
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => NumbersActivityPage(
                                  parentID: parentID,
                                  childID: childID,
                                  childName: childName,
                                ),
                              ),
                            );
                          },
                        ),
                        NumbersCircleButton(
                          title: 'Quiz',
                          icon: Icons.quiz,
                          colors: [Colors.orange, Colors.deepOrangeAccent],
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => NumbersQuizPage(
                                  parentID: parentID,
                                  childID: childID,
                                  childName: childName,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class NumbersCircleButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;

  const NumbersCircleButton({
    super.key,
    required this.title,
    required this.icon,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(100),
      child: Container(
        width: 180,
        height: 180,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10,
              offset: Offset(3, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 60, color: Colors.white),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
