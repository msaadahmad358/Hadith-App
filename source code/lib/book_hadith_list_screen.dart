import 'package:flutter/material.dart';
import 'hadithDetailScreen.dart';
import 'hadith_model.dart';

import 'home_screen .dart';
import 'main.dart' show AppColors;

/// Shows every hadith belonging to [bookName] as a simple list.
/// Tapping an item opens [HadithDetailScreen] with the full text,
/// bookmark, copy and share actions.
class BookHadithListScreen extends StatelessWidget {
  final String bookName;
  final List<Hadith> hadiths;

  const BookHadithListScreen({
    super.key,
    required this.bookName,
    required this.hadiths,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F5),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(bookName, style: const TextStyle(color: Colors.white)),
      ),
      body: hadiths.isEmpty
          ? const Center(child: Text('No hadiths found.'))
          : ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: hadiths.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final hadith = hadiths[index];
          return Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => HadithDetailScreen(hadith: hadith),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE0E0E0)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.menu_book_rounded,
                          size: 18, color: AppColors.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hadith.titleEnglish,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${hadith.book} • ${hadith.narrator}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    BookmarkToggleIcon(hadithId: hadith.id, size: 20),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}