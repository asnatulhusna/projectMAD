class ChildIDHolder {
  static String? _childID;

  static String? get childID => _childID;

  static void setChildID(String id) {
    _childID = id;
  }

  static void clear() {
    _childID = null;
  }
}
