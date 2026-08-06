import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'home_screen .dart';
import 'main.dart' show AppColors;
import 'hadith_model.dart';


class HadithDetailScreen extends StatelessWidget {
  final Hadith hadith;
  const HadithDetailScreen({super.key, required this.hadith});

  String get _shareText =>
      '${hadith.titleEnglish}\n\n${hadith.textArabic}\n\n${hadith.textEnglish}\n\n'
          'Narrated by: ${hadith.narrator}\nReference: ${hadith.reference}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F5),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: const Text('Hadith Detail', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy_outlined, color: Colors.white),
            tooltip: 'Copy',
            onPressed: () {
              Clipboard.setData(ClipboardData(text: _shareText));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Hadith copied to clipboard')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined, color: Colors.white),
            tooltip: 'Share',
            onPressed: () => Share.share(_shareText),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: BookmarkToggleIcon(hadithId: hadith.id, size: 24),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                hadith.book,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaryDark),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              hadith.titleArabic,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primaryDark, height: 1.6),
            ),
            const SizedBox(height: 8),
            Text(
              hadith.titleEnglish,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Color(0xFF222222)),
            ),
            const Divider(height: 32),
            Text(
              hadith.textArabic,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 20, height: 1.8, color: Colors.black87),
            ),
            const SizedBox(height: 16),
            Text(
              hadith.textEnglish,
              style: const TextStyle(fontSize: 15, height: 1.6, color: Colors.black87),
            ),
            const SizedBox(height: 24),
            _InfoRow(label: 'Narrated by', value: hadith.narrator),
            _InfoRow(label: 'Reference', value: hadith.reference),
            if (hadith.grade.isNotEmpty) _InfoRow(label: 'Grade', value: hadith.grade),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 13, color: Colors.black87),
          children: [
            TextSpan(text: '$label: ', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryDark)),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}