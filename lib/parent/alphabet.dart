import 'package:flutter/material.dart';
import 'alphabetQuiz.dart';
import 'alphabetActivity.dart';
import 'alphabetLesson.dart';
import 'package:alphakidz/services/record_activity.dart';

class AlphabetPage extends StatelessWidget {
  final String parentID;
  final String childID;
  final String childName;

  const AlphabetPage({
    super.key,
    required this.parentID,
    required this.childID,
    required this.childName,
  });


  @override
  Widget build(BuildContext context) {
    return _AlphabetPageWrapper(
      parentID: parentID,
      childID: childID,
      childName: childName,
      child: _AlphabetPageContent(
        parentID: parentID,
        childID: childID,
        childName: childName,
      ),
    );
  }
}

/// Wrapper to handle lifecycle events for activity logging
class _AlphabetPageWrapper extends StatefulWidget {
  final String parentID;
  final String childID;
  final String childName;
  final Widget child;

  const _AlphabetPageWrapper({
    required this.parentID,
    required this.childID,
    required this.childName,
    required this.child,
  });

  @override
  State<_AlphabetPageWrapper> createState() => _AlphabetPageWrapperState();
}

class _AlphabetPageWrapperState extends State<_AlphabetPageWrapper>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    recordActivity(
      action: 'access',
      page: 'alphabetpage',
      childID: widget.childID,
    );
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    recordActivity(
      action: 'exited',
      page: 'alphabetpage',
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

class _AlphabetPageContent extends StatelessWidget {
  final String parentID;
  final String childID;
  final String childName;

  const _AlphabetPageContent({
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
            Icon(Icons.menu_book, color: Colors.white),
            SizedBox(width: 8),
            Text(
              'Alphabet Learning',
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
                      "Let's learn the alphabet!",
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
                        AlphabetCircleButton(
                          title: 'Lesson',
                          icon: Icons.menu_book,
                          colors: [Colors.deepPurple, Colors.purpleAccent],
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AlphabetLessonPage(
                                  parentID: parentID,
                                  childID: childID,
                                  childName: childName,
                                ),
                              ),
                            );
                          },
                        ),
                        AlphabetCircleButton(
                          title: 'Activity',
                          icon: Icons.create,
                          colors: [Colors.teal, Colors.tealAccent],
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AlphabetActivityPage(
                                  parentID: parentID,
                                  childID: childID,
                                  childName: childName,
                                ),
                              ),
                            );
                          },
                        ),
                        AlphabetCircleButton(
                          title: 'Quiz',
                          icon: Icons.quiz,
                          colors: [Colors.orange, Colors.deepOrangeAccent],
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AlphabetQuizPage(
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

class AlphabetCircleButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;

  const AlphabetCircleButton({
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
