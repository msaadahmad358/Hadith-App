import 'dart:convert';
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/services.dart' show rootBundle;
import 'hadith_model.dart';

/// Loads and caches the full Jami' At-Tirmidhi hadith collection from the
/// bundled JSON asset (assets/altirmidhidata.json).
///
/// The JSON file is large (~16MB / ~4000 records) so it is parsed off the
/// UI thread using `compute`. Call [loadFromAsset] once (e.g. from a
/// FutureBuilder in HomeScreen) before reading [allHadiths].
class HadithData {
  /// Populated after [loadFromAsset] completes successfully.
  static List<Hadith> allHadiths = [];

  static bool isLoaded = false;

  /// Loads the JSON asset and parses it into [allHadiths].
  /// Safe to call multiple times - subsequent calls are no-ops once loaded.
  static Future<void> loadFromAsset() async {
    if (isLoaded) return;
    final jsonString =
    await rootBundle.loadString('assets/json/altirmidhidata.json');
    final parsed = await compute(_parseHadiths, jsonString);
    allHadiths = parsed;
    isLoaded = true;
  }
}

/// Top-level function (required for `compute`/isolate use) that turns the
/// raw JSON string into a list of [Hadith] objects.
List<Hadith> _parseHadiths(String jsonString) {
  final List<dynamic> data = json.decode(jsonString) as List<dynamic>;

  return data.map<Hadith>((raw) {
    final item = raw as Map<String, dynamic>;

    final hadithNumber = (item['hadithNumber'] ?? '').toString();

    final bookMap = item['book'] as Map<String, dynamic>?;
    final bookName = (bookMap != null && bookMap['bookName'] != null)
        ? bookMap['bookName'] as String
        : "Jami' At-Tirmidhi";

    final headingArabic = (item['headingArabic'] as String?)?.trim();
    final headingEnglish = (item['headingEnglish'] as String?)?.trim();

    final narrator = (item['englishNarrator'] as String?)?.trim() ?? '';
    final status = (item['status'] as String?)?.trim() ?? '';

    return Hadith(
      id: item['id'].toString(),
      book: bookName,
      titleArabic: (headingArabic != null && headingArabic.isNotEmpty)
          ? headingArabic
          : 'حديث رقم $hadithNumber',
      titleEnglish: (headingEnglish != null && headingEnglish.isNotEmpty)
          ? headingEnglish
          : 'Hadith No. $hadithNumber',
      textArabic: (item['hadithArabic'] as String?) ?? '',
      textEnglish: (item['hadithEnglish'] as String?) ?? '',
      narrator: narrator.isNotEmpty ? narrator : 'Unknown narrator',
      reference: '$bookName $hadithNumber',
      grade: status.isNotEmpty
          ? status[0].toUpperCase() + status.substring(1)
          : '',
    );
  }).toList();
}