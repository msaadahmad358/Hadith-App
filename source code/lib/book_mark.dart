import 'package:flutter/material.dart';
import 'hadithData.dart';

import 'home_screen .dart';

import 'main.dart' show AppColors;

import 'bookmark_service.dart';


class BookmarkScreen extends StatelessWidget {
  const BookmarkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F5),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Bookmarked Hadiths', style: TextStyle(color: Colors.white)),
      ),
      body: ValueListenableBuilder<Set<String>>(
        valueListenable: BookmarkService.instance.bookmarkedIds,
        builder: (context, bookmarkedIds, _) {
          final bookmarked = HadithData.allHadiths
              .where((h) => bookmarkedIds.contains(h.id))
              .toList();

          if (bookmarked.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bookmark_border, size: 60, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  Text('No bookmarks yet', style: TextStyle(color: Colors.grey.shade600, fontSize: 15)),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: bookmarked.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final hadith = bookmarked[index];
              return Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: null,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE0E0E0)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                hadith.titleEnglish,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                hadith.reference,
                                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        ),
                        BookmarkToggleIcon(hadithId: hadith.id, size: 22),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}