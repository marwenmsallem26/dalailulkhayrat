import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../chapters/domain/entities/chapter.dart';
import '../../chapters/presentation/bloc/chapters_event.dart';
import '../../chapters/presentation/bloc/chapters_bloc.dart';
import '../../chapters/presentation/bloc/chapters_state.dart';
import '../../settings/presentation/bloc/settings_bloc.dart';
import '../../settings/presentation/bloc/settings_event.dart';
import '../../settings/presentation/bloc/settings_state.dart';
import '../../reader/presentation/chapter_page.dart';
import '../../../shared/painters/custom_painters.dart';
import '../../../shared/widgets/custom_widgets.dart';

class IndexPage extends StatefulWidget {
  const IndexPage({super.key});

  @override
  State<IndexPage> createState() => _IndexPageState();
}

class _IndexPageState extends State<IndexPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const headerBg = Color(0xFF21130D);
    const contentBg = Color(0xFFD6C5A1);
    const headerText = contentBg;
    const contentText = Color(0xFF000000);

    return Scaffold(
      backgroundColor: contentBg,
      body: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.02,
              child: CustomPaint(painter: IslamicGeometricBG(color: headerBg)),
            ),
          ),
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildHeader(context, headerBg, headerText),
              
              BlocBuilder<ChaptersBloc, ChaptersState>(
                builder: (context, state) {
                  if (state is ChaptersLoaded) {
                    if (state.chapters.isEmpty) {
                      return const SliverToBoxAdapter(
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.only(top: 100),
                            child: Text('لا توجد فصول متوفرة حالياً'),
                          ),
                        ),
                      );
                    }

                    final categories = <String, List<Chapter>>{};
                    for (var chapter in state.chapters) {
                      categories.putIfAbsent(chapter.category, () => []).add(chapter);
                    }

                    return SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final category = categories.keys.elementAt(index);
                            final chapters = categories[category]!;
                            
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(0, 32, 0, 16),
                                  child: Row(
                                    children: [
                                      Text(
                                        category,
                                        style: const TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          fontFamily: 'Rabat',
                                          color: Color(0xFF21130D),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Container(
                                          height: 1,
                                          color: const Color(0xFF21130D).withValues(alpha: 0.1),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                ...chapters.map((chapter) {
                                  final isHizbToday = state.hizbOfTheDay.any((h) => h.number == chapter.number);
                                  return _buildChapterTile(context, chapter, contentText, isHizbToday: isHizbToday);
                                }),
                              ],
                            );
                          },
                          childCount: categories.length,
                        ),
                      ),
                    );
                  } else if (state is ChaptersError) {
                    return SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(40.0),
                          child: Column(
                            children: [
                              const Icon(Icons.error_outline, color: Colors.red, size: 48),
                              const SizedBox(height: 16),
                              Text('خطأ في تحميل الفصول: ${state.message}'),
                              TextButton(
                                onPressed: () => context.read<ChaptersBloc>().add(LoadChaptersEvent()),
                                child: const Text('إعادة المحاولة'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }
                  return SliverToBoxAdapter(
                    child: SizedBox(
                      height: 300,
                      child: Center(child: SacredLoading(color: contentText)),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Color headerBg, Color headerText) {
    return SliverAppBar(
      expandedHeight: 260,
      pinned: true,
      elevation: 0,
      backgroundColor: headerBg,
      surfaceTintColor: headerBg,
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        titlePadding: const EdgeInsets.only(bottom: 12),
        title: LayoutBuilder(
          builder: (context, constraints) {
            final double top = constraints.biggest.height;
            final bool isCollapsed = top <= (MediaQuery.of(context).padding.top + kToolbarHeight + 15);
            return AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: isCollapsed ? 1.0 : 0.0,
              child: const Text(
                'دَلائِلُ الْخَيْرَاتِ',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFD6C5A1),
                  fontFamily: 'Rabat',
                ),
              ),
            );
          },
        ),
        background: ClipRect(
          child: Container(
            color: headerBg,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: FittedBox( // هذا هو الحل السحري: سيصغر المحتوى بدلاً من التسبب في خطأ
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'دَلائِلُ الْخَيْرَاتِ',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 52,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFD6C5A1),
                          fontFamily: 'Rabat',
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'وَشَوَارِقُ الأَنْوَارِ',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 28,
                          color: const Color(0xFFD6C5A1).withValues(alpha: 0.7),
                          fontFamily: 'Rabat',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: 120,
                        height: 1.2,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFFD6C5A1).withValues(alpha: 0),
                              const Color(0xFFD6C5A1).withValues(alpha: 0.5),
                              const Color(0xFFD6C5A1).withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search_rounded, color: Color(0xFFD6C5A1), size: 24),
          onPressed: () => _showSearch(context, headerBg, headerText),
        ),
        IconButton(
          icon: const Icon(Icons.bookmark_rounded, color: Color(0xFFD6C5A1), size: 24),
          onPressed: () => Navigator.pushNamed(context, '/bookmarks'),
        ),
        IconButton(
          icon: const Icon(Icons.settings_rounded, color: Color(0xFFD6C5A1), size: 24),
          onPressed: () => _showGeneralSettings(context, headerBg, headerText),
        ),
      ],
    );
  }

  Widget _buildChapterTile(BuildContext context, Chapter chapter, Color color, {bool isHizbToday = false}) {
    const charcoal = Color(0xFF21130D);
    const parchment = Color(0xFFD6C5A1);
    const sacredRed = Color(0xFF912C21);
    const sacredGreen = Color(0xFF2E5A27);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: parchment,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: isHizbToday ? sacredGreen.withValues(alpha: 0.5) : charcoal.withValues(alpha: 0.15),
          width: isHizbToday ? 2.0 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: isHizbToday ? sacredGreen.withValues(alpha: 0.1) : charcoal.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            Navigator.push(context, MaterialPageRoute(builder: (_) => ChapterPage(chapter: chapter)));
          },
          borderRadius: BorderRadius.circular(4),
          child: Stack(
            children: [
              if (isHizbToday)
                Positioned(
                  top: 0,
                  left: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: const BoxDecoration(
                      color: sacredGreen,
                      borderRadius: BorderRadius.only(bottomRight: Radius.circular(8)),
                    ),
                    child: const Text(
                      'ورد اليوم',
                      style: TextStyle(color: parchment, fontSize: 10, fontWeight: FontWeight.bold, fontFamily: 'Rabat'),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isHizbToday ? sacredGreen.withValues(alpha: 0.1) : sacredRed.withValues(alpha: 0.05),
                        border: Border.all(color: isHizbToday ? sacredGreen : sacredRed, width: 1.5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          '${chapter.number}',
                          style: TextStyle(
                            color: isHizbToday ? sacredGreen : sacredRed,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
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
                            style: const TextStyle(
                              color: charcoal,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Rabat',
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: isHizbToday ? sacredGreen : sacredGreen.withValues(alpha: 0.4),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                chapter.category,
                                style: TextStyle(
                                  color: isHizbToday ? sacredGreen : charcoal.withValues(alpha: 0.5),
                                  fontSize: 14,
                                  fontWeight: isHizbToday ? FontWeight.bold : FontWeight.w500,
                                  fontFamily: 'Rabat',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    _buildFontSelector(context, charcoal),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.arrow_forward_ios_rounded, 
                      color: (isHizbToday ? sacredGreen : sacredRed).withValues(alpha: 0.3), 
                      size: 16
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

  Widget _buildFontSelector(BuildContext context, Color color) {
    return PopupMenuButton<String>(
      icon: Icon(Icons.text_fields_rounded, color: color.withValues(alpha: 0.4), size: 22),
      tooltip: 'اختر نوع الخط',
      offset: const Offset(0, 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      color: const Color(0xFFD6C5A1),
      onSelected: (String fontFamily) {
        HapticFeedback.selectionClick();
        context.read<SettingsBloc>().add(UpdateFontFamilyEvent(fontFamily));
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
        const PopupMenuItem<String>(
          value: 'Rabat',
          child: Text(
            'خط الرباط الأندلسي',
            style: TextStyle(fontFamily: 'Rabat', color: Color(0xFF21130D)),
          ),
        ),
        const PopupMenuItem<String>(
          value: 'Times New Roman',
          child: Text(
            'Times New Roman',
            style: TextStyle(fontFamily: 'Times New Roman', color: Color(0xFF21130D)),
          ),
        ),
      ],
    );
  }

  void _showSearch(BuildContext context, Color themeColor, Color textColor) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, scrollController) => Container(
          decoration: BoxDecoration(
            color: textColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(width: 50, height: 5, decoration: BoxDecoration(color: themeColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10))),
              ),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        style: TextStyle(color: themeColor, fontFamily: 'Rabat'),
                        onChanged: (query) => context.read<ChaptersBloc>().add(SearchChaptersEvent(query)),
                        decoration: InputDecoration(
                          hintText: 'ابحث في المتن والعناوين...',
                          hintStyle: TextStyle(fontFamily: 'Rabat', color: themeColor.withValues(alpha: 0.3)),
                          prefixIcon: Icon(Icons.search, color: themeColor),
                          filled: true,
                          fillColor: themeColor.withValues(alpha: 0.05),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: themeColor),
                      onPressed: () {
                        _searchController.clear();
                        context.read<ChaptersBloc>().add(SearchChaptersEvent(''));
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: BlocBuilder<ChaptersBloc, ChaptersState>(
                  builder: (context, state) {
                    if (state is ChaptersLoaded) {
                      if (state.searchQuery.isEmpty) {
                        return Center(child: Icon(Icons.search_rounded, size: 80, color: themeColor.withValues(alpha: 0.05)));
                      }
                      return ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        itemCount: state.searchResults.length,
                        itemBuilder: (context, index) => _buildChapterTile(context, state.searchResults[index], themeColor),
                      );
                    }
                    return const SacredLoading();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showGeneralSettings(BuildContext context, Color themeColor, Color textColor) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: textColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.fromLTRB(28, 20, 28, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 50, height: 5, decoration: BoxDecoration(color: themeColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10))),
            const SizedBox(height: 32),
            Text('الإعدادات العامة', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, fontFamily: 'Rabat', color: themeColor)),
            const SacredDivider(width: 200),
            BlocBuilder<SettingsBloc, SettingsState>(
              builder: (context, state) {
                final enabled = state is SettingsLoaded ? state.settings.notificationsEnabled : true;
                return ListTile(
                  leading: Icon(Icons.notifications_active_outlined, color: themeColor),
                  title: Text('تنبيهات الأوراد', style: TextStyle(fontFamily: 'Rabat', fontWeight: FontWeight.bold, color: themeColor)),
                  trailing: Switch(
                    value: enabled, 
                    onChanged: (v) => context.read<SettingsBloc>().add(ToggleNotificationsEvent(v)), 
                    activeThumbColor: themeColor,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
