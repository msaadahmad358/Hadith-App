import 'package:flutter/material.dart';
import 'package:hadithapp/searchScreen.dart';
import 'book_mark.dart';
import 'hadithData.dart';

import 'book_hadith_list_screen.dart';
import 'main.dart' show AppColors;
import 'hadith_model.dart';

import 'bookmark_service.dart';

/// Simple descriptor for a book card shown on the Home screen.
/// Only [active] books actually have data wired up (currently only
/// Jami' At-Tirmidhi, since that's the dataset we have).
class _BookInfo {
  final String name;
  final bool active;
  const _BookInfo(this.name, this.active);
}

const List<_BookInfo> _books = [
  _BookInfo("Jami' At-Tirmidhi", true),
  _BookInfo('Sahih Al-Bukhari', false),
  _BookInfo('Sahih Muslim', false),
  _BookInfo('Sunan Abu Dawud', false),
  _BookInfo("Sunan An-Nasa'i", false),
  _BookInfo('Sunan Ibn Majah', false),
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const String _bannerImageUrl =
      'https://umrahtransit.com/_next/image?url=%2Fimages%2Fhubs%2Fmadinah_guide_hero.png&w=1920&q=75';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<void> _loadFuture;

  @override
  void initState() {
    super.initState();
    _loadFuture = HadithData.loadFromAsset();
  }

  void _retry() {
    setState(() {
      _loadFuture = HadithData.loadFromAsset();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F5),
      drawer: _AppDrawer(),
      body: SafeArea(
        child: FutureBuilder<void>(
          future: _loadFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(color: AppColors.primary),
                    const SizedBox(height: 16),
                    Text(
                      'Loading hadiths...',
                      style: TextStyle(
                          color: AppColors.primaryDark.withOpacity(0.8),
                          fontSize: 13),
                    ),
                  ],
                ),
              );
            }
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 46, color: Colors.redAccent),
                      const SizedBox(height: 12),
                      const Text(
                        'Failed to load hadiths.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: _retry,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }
            return _buildContent(context);
          },
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final hadiths = HadithData.allHadiths;

    return CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              backgroundColor: const Color(0xFFF7F7F5),
              elevation: 0,
              title: const Text(
                'Hadith Sharif',
                style: TextStyle(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.bookmark, color: AppColors.primaryDark),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const BookmarkScreen()),
                    );
                  },
                ),
                const SizedBox(width: 4),
              ],
            ),

            // ===== Banner =====
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SizedBox(
                    height: 160,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          HomeScreen._bannerImageUrl,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return Container(
                              color: AppColors.primary.withOpacity(0.15),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.gold,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: AppColors.primary,
                              child: const Icon(Icons.mosque_rounded,
                                  size: 48, color: AppColors.gold),
                            );
                          },
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withOpacity(0.05),
                                Colors.black.withOpacity(0.55),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 16,
                          bottom: 14,
                          right: 16,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Sayings of the Prophet ﷺ',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.95),
                                  fontSize: 16,
                                  fontStyle: FontStyle.italic,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${hadiths.length} authentic hadiths at your fingertips',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ===== Search bar =====
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SearchScreen()),
                    );
                  },
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE0E0E0)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.search, color: Colors.grey, size: 22),
                        SizedBox(width: 10),
                        Text(
                          'Search hadith by title or narrator...',
                          style: TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ===== Quick Access tiles (5) =====
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  'Quick Access',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 96,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  children: [
                    _QuickTile(
                      icon: Icons.menu_book_rounded,
                      label: 'All Hadiths',
                      colors: const [Color(0xFF0F6B5C), Color(0xFF14877A)],
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BookHadithListScreen(
                              bookName: "Jami' At-Tirmidhi",
                              hadiths: hadiths,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 12),
                    _QuickTile(
                      icon: Icons.bookmark_rounded,
                      label: 'Bookmarks',
                      colors: const [Color(0xFFB8860B), Color(0xFFD4AF37)],
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const BookmarkScreen()),
                        );
                      },
                    ),
                    const SizedBox(width: 12),
                    _QuickTile(
                      icon: Icons.search_rounded,
                      label: 'Search',
                      colors: const [Color(0xFF1D6FA5), Color(0xFF3E93C9)],
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const SearchScreen()),
                        );
                      },
                    ),
                    const SizedBox(width: 12),
                    _QuickTile(
                      icon: Icons.share_rounded,
                      label: 'Share App',
                      colors: const [Color(0xFF3B5B92), Color(0xFF5E7FB8)],
                      onTap: () {
                        // Hook up share_plus later if needed.
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  'Hadith Books',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ),

            // ===== Book cards grid (corner-png decorative style) =====
            // Only Jami' At-Tirmidhi is wired to real data for now; the
            // other five are shown as "Coming soon" placeholders.
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.95,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _BookCard(
                    book: _books[index],
                    hadithCount: hadiths.length,
                  ),
                  childCount: _books.length,
                ),
              ),
            ),
          ],
    );
  }
}

/// ===== Quick access tile used in the horizontal "Quick Access" row =====
class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final List<Color> colors;
  final VoidCallback onTap;

  const _QuickTile({
    required this.icon,
    required this.label,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        width: 84,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: colors.last.withOpacity(0.35),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ===== Book selection card shown in the "Hadith Books" grid =====
/// Only the active book (Jami' At-Tirmidhi) navigates anywhere; the rest
/// show a "coming soon" message since there's no data for them yet.
class _BookCard extends StatelessWidget {
  final _BookInfo book;
  final int hadithCount;
  const _BookCard({required this.book, required this.hadithCount});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          if (!book.active) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('${book.name} — coming soon')),
            );
            return;
          }
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BookHadithListScreen(
                bookName: book.name,
                hadiths: HadithData.allHadiths,
              ),
            ),
          );
        },
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.white, Color(0xFFFCFBF6)],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(top: 0, left: 0, child: Transform.scale(scaleX: -1, child: Image.asset('assets/corner.png', width: 45, height: 45))),
                Positioned(top: 0, right: 0, child: Image.asset('assets/corner.png', width: 45, height: 45)),
                Positioned(bottom: 0, left: 0, child: Transform.scale(scaleX: -1, scaleY: -1, child: Image.asset('assets/corner.png', width: 45, height: 45))),
                Positioned(bottom: 0, right: 0, child: Transform.scale(scaleY: -1, child: Image.asset('assets/corner.png', width: 45, height: 45))),

                if (!book.active)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Icon(Icons.lock_outline, size: 16, color: Colors.grey.shade500),
                  ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 18),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.menu_book_rounded,
                        size: 26,
                        color: AppColors.primary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        book.name,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDark,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: 16), color: const Color(0xFFEEEEEE)),
                      const SizedBox(height: 6),
                      Text(
                        book.active ? '$hadithCount hadiths' : 'Coming soon',
                        style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

    );
  }
}

/// ===== Decorative card with corner.png ornaments + bookmark toggle =====
/// (Kept for reuse — e.g. displayed inside BookHadithListScreen.)
class HadithCard extends StatelessWidget {
  final Hadith hadith;
  const HadithCard({super.key, required this.hadith});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          // Navigator.push(
          //   context,
          //   MaterialPageRoute(builder: (_) => HadithDetailScreen(hadith: hadith)),
          // );
        },
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.white, Color(0xFFFCFBF6)],
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(top: 0, left: 0, child: Transform.scale(scaleX: -1, child: Image.asset('assets/corner.png', width: 45, height: 45))),
              Positioned(top: 0, right: 0, child: Image.asset('assets/corner.png', width: 45, height: 45)),
              Positioned(bottom: 0, left: 0, child: Transform.scale(scaleX: -1, scaleY: -1, child: Image.asset('assets/corner.png', width: 45, height: 45))),
              Positioned(bottom: 0, right: 0, child: Transform.scale(scaleY: -1, child: Image.asset('assets/corner.png', width: 45, height: 45))),

              // Bookmark toggle, top-right, sits above the corner ornament
              Positioned(
                top: 6,
                right: 6,
                child: BookmarkToggleIcon(hadithId: hadith.id, size: 18),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 18),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      hadith.titleArabic,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      hadith.titleEnglish,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF333333)),
                    ),
                    const SizedBox(height: 8),
                    Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: 16), color: const Color(0xFFEEEEEE)),
                    const SizedBox(height: 6),
                    Text(
                      hadith.reference,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reusable bookmark-toggle icon (ValueListenableBuilder driven)
class BookmarkToggleIcon extends StatelessWidget {
  final String hadithId;
  final double size;
  const BookmarkToggleIcon({super.key, required this.hadithId, this.size = 24});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: BookmarkService.instance.bookmarkedIds,
      builder: (context, bookmarks, _) {
        final isBookmarked = bookmarks.contains(hadithId);
        return GestureDetector(
          onTap: () => BookmarkService.instance.toggleBookmark(hadithId),
          child: Icon(
            isBookmarked ? Icons.bookmark : Icons.bookmark_outline,
            color: isBookmarked ? AppColors.gold : Colors.grey,
            size: size,
          ),
        );
      },
    );
  }
}

/// ===== Drawer =====
class _AppDrawer extends StatelessWidget {
  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryDark],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.mosque_rounded, color: Colors.white, size: 34),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Hadith Sharif',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                ),
                const SizedBox(height: 4),
                Text(
                  'Version 1.0.0',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 16),
                Text(
                  'A simple, elegant collection of authentic hadiths to read, search and bookmark for daily reflection.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13.5, color: Colors.grey.shade800, height: 1.5),
                ),
                const SizedBox(height: 20),
                Container(height: 1, color: const Color(0xFFEEEEEE)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.favorite, size: 14, color: Colors.red.shade300),
                    const SizedBox(width: 6),
                    Text(
                      'Made with care for the Ummah',
                      style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600, fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _drawerTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 19, color: AppColors.primary),
                ),
                const SizedBox(width: 14),
                Text(
                  title,
                  style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: Color(0xFF333333)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFFF7F7F5),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primary, AppColors.primaryDark],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.mosque_rounded, color: Colors.white, size: 30),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Hadith Sharif',
                    style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Sayings of the Prophet ﷺ',
                    style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12, fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _drawerTile(
              icon: Icons.home_rounded,
              title: 'Home',
              onTap: () => Navigator.pop(context),
            ),
            _drawerTile(
              icon: Icons.search_rounded,
              title: 'Search Hadith',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen()));
              },
            ),
            _drawerTile(
              icon: Icons.bookmark_rounded,
              title: 'Bookmarks',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const BookmarkScreen()));
              },
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Divider(height: 1, color: Color(0xFFE0E0E0)),
            ),
            _drawerTile(
              icon: Icons.share_rounded,
              title: 'Share App',
              onTap: () => Navigator.pop(context),
            ),
            _drawerTile(
              icon: Icons.info_rounded,
              title: 'About',
              onTap: () => _showAboutDialog(context),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Center(
                child: Text(
                  'Version 1.0.0',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}