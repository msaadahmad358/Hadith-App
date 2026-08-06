import 'package:flutter/foundation.dart';

/// Simple in-memory bookmark manager (ValueNotifier driven so UI auto-updates)
class BookmarkService {
  BookmarkService._internal();
  static final BookmarkService instance = BookmarkService._internal();

  final ValueNotifier<Set<String>> bookmarkedIds = ValueNotifier<Set<String>>({});

  bool isBookmarked(String hadithId) => bookmarkedIds.value.contains(hadithId);

  void toggleBookmark(String hadithId) {
    final current = Set<String>.from(bookmarkedIds.value);
    if (current.contains(hadithId)) {
      current.remove(hadithId);
    } else {
      current.add(hadithId);
    }
    bookmarkedIds.value = current;
  }
}