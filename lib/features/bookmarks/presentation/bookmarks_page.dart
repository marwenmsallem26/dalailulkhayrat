import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../chapters/domain/entities/chapter.dart';
import '../../chapters/presentation/bloc/chapters_bloc.dart';
import '../../chapters/presentation/bloc/chapters_state.dart';
import '../../settings/presentation/bloc/settings_bloc.dart';
import '../../settings/presentation/bloc/settings_state.dart';
import '../../reader/presentation/chapter_page.dart';
import '../../../shared/widgets/custom_widgets.dart';

class BookmarksPage extends StatelessWidget {
  const BookmarksPage({super.key});

  @override
  Widget build(BuildContext context) {
    const headerBg = Color(0xFF21130D);
    const contentBg = Color(0xFFD6C5A1);

    return Scaffold(
      backgroundColor: contentBg,
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, settingsState) {
          if (settingsState is SettingsLoaded) {
            final bookmarks = settingsState.settings.bookmarks;
            
            return BlocBuilder<ChaptersBloc, ChaptersState>(
              builder: (context, chaptersState) {
                if (chaptersState is ChaptersLoaded) {
                  final bookmarkedChapters = chaptersState.chapters
                      .where((c) => bookmarks.contains(c.number))
                      .toList();

                  return CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      _buildAppBar(context, headerBg, contentBg),
                      
                      const SliverToBoxAdapter(child: SizedBox(height: 32)),
                      
                      if (bookmarkedChapters.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 40),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.bookmark_outline_rounded, size: 80, color: headerBg.withValues(alpha: 0.1)),
                                  const SizedBox(height: 24),
                                  const Text(
                                    'الْمَحْفُوظَاتُ الشَّرِيفَةُ خَالِيَةٌ',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Rabat',
                                      color: headerBg,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'أضف فصولاً للرجوع إليها لاحقاً بضغطة واحدة',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontFamily: 'Rabat',
                                      color: headerBg.withValues(alpha: 0.6),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) => _buildBookmarkItem(context, bookmarkedChapters[index], headerBg, contentBg),
                              childCount: bookmarkedChapters.length,
                            ),
                          ),
                        ),
                    ],
                  );
                }
                return const Center(child: SacredLoading());
              },
            );
          }
          return const Center(child: SacredLoading());
        },
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, Color headerBg, Color contentBg) {
    return SliverAppBar(
      expandedHeight: 160,
      pinned: true,
      elevation: 0,
      centerTitle: true,
      backgroundColor: headerBg,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios_new, color: contentBg, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        title: Text(
          'الْمَحْفُوظَاتُ الشَّرِيفَةُ',
          style: TextStyle(
            fontFamily: 'Rabat',
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: contentBg,
          ),
        ),
        background: Center(
          child: Opacity(
            opacity: 0.05,
            child: Icon(Icons.bookmark_rounded, size: 120, color: contentBg),
          ),
        ),
      ),
    );
  }

  Widget _buildBookmarkItem(BuildContext context, Chapter chapter, Color headerBg, Color contentBg) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            Navigator.of(context).push(MaterialPageRoute(builder: (context) => ChapterPage(chapter: chapter)));
          },
          borderRadius: BorderRadius.circular(4),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: contentBg,
              border: Border.all(color: headerBg.withValues(alpha: 0.15), width: 1.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    border: Border.all(color: headerBg, width: 1.5),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Center(
                    child: Text(
                      '${chapter.number}',
                      style: TextStyle(
                        color: headerBg,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        fontFamily: 'Rabat',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        chapter.title,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Rabat',
                          color: headerBg,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        chapter.category,
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Rabat',
                          color: headerBg.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded, color: headerBg.withValues(alpha: 0.2), size: 14),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
