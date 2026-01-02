class ChildProgressTracker {
  static Map<String, int> _progress = {};

  static void addClick(String childID) {
    if (_progress.containsKey(childID)) {
      _progress[childID] = _progress[childID]! + 1;
    } else {
      _progress[childID] = 1;
    }
  }

  static int getClicks(String childID) {
    return _progress[childID] ?? 0;
  }

  static int getLevel(String childID) {
    final clicks = getClicks(childID);
    if (clicks <= 4) return 1;
    if (clicks <= 9) return 2;
    return 3;
  }
}
