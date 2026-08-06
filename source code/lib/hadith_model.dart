class Hadith {
  final String id;
  final String book;
  final String titleArabic;
  final String titleEnglish;
  final String textArabic;
  final String textEnglish;
  final String narrator;
  final String reference;
  final String grade;

  const Hadith({
    required this.id,
    required this.book,
    required this.titleArabic,
    required this.titleEnglish,
    required this.textArabic,
    required this.textEnglish,
    required this.narrator,
    required this.reference,
    this.grade = '',
  });
}