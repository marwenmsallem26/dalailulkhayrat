import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../chapters/domain/entities/chapter.dart';
import '../../chapters/presentation/bloc/chapters_bloc.dart';
import '../../chapters/presentation/bloc/chapters_state.dart';
import '../../settings/presentation/bloc/settings_bloc.dart';
import '../../settings/presentation/bloc/settings_event.dart';
import '../../settings/presentation/bloc/settings_state.dart';
import '../../settings/domain/entities/app_settings.dart';
import '../../../core/services/share_service.dart';
import '../../../shared/painters/custom_painters.dart';
import '../../../shared/widgets/custom_widgets.dart';

class ChapterPage extends StatefulWidget {
  final Chapter chapter;

  const ChapterPage({super.key, required this.chapter});

  @override
  State<ChapterPage> createState() => _ChapterPageState();
}

class _ChapterPageState extends State<ChapterPage> with SingleTickerProviderStateMixin {
  late ScrollController _scrollController;
  late AnimationController _headerAnimController;
  final GlobalKey _shareKey = GlobalKey();
  final ValueNotifier<double> _scrollOpacity = ValueNotifier<double>(1.0);

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _headerAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    
    _scrollController.addListener(_onScroll);
    _headerAnimController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SettingsBloc>().add(UpdateLastReadChapterEvent(widget.chapter.number));
    });
  }

  void _onScroll() {
    final double offset = _scrollController.offset;
    final double newOpacity = (1 - (offset / 200)).clamp(0.0, 1.0);
    if (_scrollOpacity.value != newOpacity) {
      _scrollOpacity.value = newOpacity;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _headerAnimController.dispose();
    _scrollOpacity.dispose();
    super.dispose();
  }

  void _showSettingsBottomSheet(BuildContext context, AppSettings settings) {
    HapticFeedback.mediumImpact();
    const headerBg = Color(0xFF21130D);
    const contentBg = Color(0xFFD6C5A1);
    const contentText = Color(0xFF000000);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) {
        return BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            final currentSettings = state is SettingsLoaded ? state.settings : settings;
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.85,
              ),
              decoration: BoxDecoration(
                color: contentBg,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 40, spreadRadius: 10)
                ],
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(28, 20, 28, 40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                  Container(
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: headerBg.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'تنسيق القراءة الشريفة',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Rabat',
                      color: headerBg,
                    ),
                  ),
                  const SacredDivider(width: 200, color: headerBg),
                  
                  _buildSettingSection(
                    'وضع الصحيفة',
                    Row(
                      children: ReadingMode.values.map((mode) {
                        final isSelected = currentSettings.readingMode == mode;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              context.read<SettingsBloc>().add(UpdateReadingModeEvent(mode));
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                color: isSelected 
                                    ? headerBg 
                                    : Colors.black.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  mode == ReadingMode.light ? 'نهاري' : (mode == ReadingMode.sepia ? 'ورقي' : 'ليلي'),
                                  style: TextStyle(
                                    color: isSelected ? contentBg : headerBg,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    fontFamily: 'Rabat',
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    headerBg,
                  ),
                  const SizedBox(height: 32),
                  _buildSettingSection(
                    'ميزان الخط المبارك',
                    Column(
                      children: [
                        // Font Size Preview
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: headerBg.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: headerBg.withValues(alpha: 0.1)),
                          ),
                          child: Center(
                            child: Text(
                              'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 22 * currentSettings.fontScale,
                                fontFamily: 'Rabat',
                                color: headerBg,
                              ),
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            _roundIconButton(Icons.remove_rounded, headerBg, contentBg, () {
                               HapticFeedback.lightImpact();
                               if (currentSettings.fontScale > 0.8) {
                                 context.read<SettingsBloc>().add(UpdateFontScaleEvent(currentSettings.fontScale - 0.1));
                               }
                            }),
                            Expanded(
                              child: SliderTheme(
                                data: SliderThemeData(
                                  activeTrackColor: headerBg,
                                  inactiveTrackColor: headerBg.withValues(alpha: 0.1),
                                  thumbColor: headerBg,
                                  overlayColor: headerBg.withValues(alpha: 0.1),
                                  trackHeight: 6,
                                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                                ),
                                child: Slider(
                                  value: currentSettings.fontScale,
                                  min: 0.8,
                                  max: 2.2,
                                  onChanged: (value) => context.read<SettingsBloc>().add(UpdateFontScaleEvent(value)),
                                ),
                              ),
                            ),
                            _roundIconButton(Icons.add_rounded, headerBg, contentBg, () {
                               HapticFeedback.lightImpact();
                               if (currentSettings.fontScale < 2.2) {
                                 context.read<SettingsBloc>().add(UpdateFontScaleEvent(currentSettings.fontScale + 0.1));
                               }
                            }),
                          ],
                        ),
                      ],
                    ),
                    headerBg,
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

  Widget _roundIconButton(IconData icon, Color headerBg, Color contentBg, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: headerBg.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: headerBg, size: 20),
      ),
    );
  }

  Widget _buildSettingSection(String title, Widget child, Color headerBg) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamily: 'Rabat',
            color: headerBg.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 16),
        child,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, settingsState) {
        if (settingsState is SettingsLoaded) {
          final settings = settingsState.settings;
          return BlocBuilder<ChaptersBloc, ChaptersState>(
            builder: (context, chaptersState) {
              if (chaptersState is ChaptersLoaded) {
                final allChapters = chaptersState.chapters;
                final lines = widget.chapter.content.split('\n').where((l) => l.trim().isNotEmpty).toList();
                
                const charcoal = Color(0xFF21130D);
                const parchment = Color(0xFFD6C5A1);
                const sepiaBg = Color(0xFFF4ECD8);
                const islamicGreen = Color(0xFF2E5A27);
                const goldAccent = Color(0xFFC5A059);

                Color bgColor;
                Color textColor;
                Color tashkeelColor;
                Color accentColor;
                Color headerColor = charcoal;
                Color headerTextColor = parchment;

                switch (settings.readingMode) {
                  case ReadingMode.dark:
                    bgColor = charcoal;
                    textColor = parchment.withValues(alpha: 0.9);
                    tashkeelColor = goldAccent.withValues(alpha: 0.7);
                    accentColor = goldAccent;
                    break;
                  case ReadingMode.sepia:
                    bgColor = sepiaBg;
                    textColor = charcoal;
                    tashkeelColor = islamicGreen;
                    accentColor = charcoal;
                    break;
                  case ReadingMode.light:
                  default:
                    bgColor = Colors.white;
                    textColor = Colors.black;
                    tashkeelColor = islamicGreen;
                    accentColor = charcoal;
                    break;
                }

                final cardColor = bgColor;

                return Scaffold(
                  backgroundColor: bgColor,
                  body: Directionality(
                    textDirection: TextDirection.rtl,
                    child: CustomScrollView(
                      controller: _scrollController,
                      physics: const BouncingScrollPhysics(),
                      slivers: [
                        SliverAppBar(
                          expandedHeight: 200,
                          pinned: true,
                          elevation: 0,
                          stretch: true,
                          backgroundColor: headerColor,
                          flexibleSpace: FlexibleSpaceBar(
                            stretchModes: const [StretchMode.zoomBackground, StretchMode.blurBackground],
                            centerTitle: true,
                            title: ValueListenableBuilder<double>(
                              valueListenable: _scrollOpacity,
                              builder: (context, opacity, _) {
                                return Opacity(
                                  opacity: 1 - opacity,
                                  child: Text(
                                    widget.chapter.title,
                                    style: TextStyle(fontFamily: settings.fontFamily, fontWeight: FontWeight.bold, fontSize: 18, color: headerTextColor),
                                  ),
                                );
                              },
                            ),
                            background: Center(
                              child: ValueListenableBuilder<double>(
                                valueListenable: _scrollOpacity,
                                builder: (context, opacity, _) {
                                  return Opacity(
                                    opacity: opacity,
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const SizedBox(height: 40),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 24),
                                          child: Text(
                                            widget.chapter.title,
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: headerTextColor,
                                              fontSize: 32,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: settings.fontFamily,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          leading: IconButton(
                            icon: Icon(Icons.arrow_back_ios_new, color: headerTextColor),
                            onPressed: () => Navigator.pop(context),
                          ),
                          actions: [
                            IconButton(
                              icon: Icon(
                                settings.bookmarks.contains(widget.chapter.number)
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                color: headerTextColor,
                              ),
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                context.read<SettingsBloc>().add(ToggleBookmarkEvent(widget.chapter.number));
                              },
                            ),
                            IconButton(
                              icon: Icon(Icons.share_outlined, color: headerTextColor),
                              onPressed: () {
                                HapticFeedback.heavyImpact();
                                ShareService.shareWidgetAsImage(_shareKey, fileName: 'chapter_${widget.chapter.number}');
                              },
                            ),
                            IconButton(
                              icon: Icon(Icons.format_size_rounded, color: headerTextColor),
                              onPressed: () => _showSettingsBottomSheet(context, settings),
                            ),
                          ],
                        ),
                        
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
                          sliver: SliverToBoxAdapter(
                            child: RepaintBoundary(
                              key: _shareKey,
                              child: IslamicOrnamentalFrame(
                                panelColor: cardColor,
                                showGlow: true,
                                padding: 24,
                                child: Column(
                                  children: [
                                    // Ornamental Chapter Number
                                    SizedBox(
                                      width: 60,
                                      height: 60,
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          CustomPaint(
                                            size: const Size(60, 60),
                                            painter: ZellijNumberShapePainter(color: goldAccent),
                                          ),
                                          Text(
                                            widget.chapter.number.toString(),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Rabat',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    ColoredTashkeelText(
                                      text: widget.chapter.title,
                                      style: TextStyle(
                                        fontSize: 32,
                                        color: accentColor,
                                        fontFamily: settings.fontFamily,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    SacredDivider(width: 120, color: goldAccent),
                                    if (widget.chapter.excerpt != null)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 8),
                                        child: Text(
                                          widget.chapter.excerpt!,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: accentColor.withValues(alpha: 0.6),
                                            fontStyle: FontStyle.italic,
                                            fontFamily: 'Rabat',
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),

                        SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          sliver: SliverToBoxAdapter(
                            child: widget.chapter.imagePath != null
                                ? Padding(
                                    padding: const EdgeInsets.only(bottom: 24),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(16),
                                      child: Image.asset(
                                        widget.chapter.imagePath!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Container(
                                            height: 200,
                                            decoration: BoxDecoration(
                                              color: Colors.black.withValues(alpha: 0.05),
                                              borderRadius: BorderRadius.circular(16),
                                            ),
                                            child: const Center(
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(Icons.image_not_supported_outlined, size: 48, color: Colors.grey),
                                                  SizedBox(height: 12),
                                                  Text(
                                                    'الصورة غير متوفرة حالياً',
                                                    style: TextStyle(fontFamily: 'Rabat', color: Colors.grey),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ),

                        SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final line = lines[index];
                                return Container(
                                  color: cardColor,
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                                  child: ColoredTashkeelText(
                                    text: line.trim(),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 26 * settings.fontScale,
                                      color: textColor,
                                      height: 2.3,
                                      fontFamily: settings.fontFamily,
                                    ),
                                    tashkeelColor: tashkeelColor,
                                  ),
                                );
                              },
                              childCount: lines.length,
                            ),
                          ),
                        ),

                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                          sliver: SliverToBoxAdapter(
                            child: Container(
                              color: cardColor,
                              padding: const EdgeInsets.fromLTRB(24, 0, 24, 48),
                              child: Column(
                                children: [
                                  const SizedBox(height: 48),
                                  SacredDivider(color: accentColor),
                                  const SizedBox(height: 32),
                                  Row(
                                    children: [
                                      if (widget.chapter.number > 1)
                                        Expanded(
                                          child: ManuscriptButton(
                                            text: 'السابق',
                                            isPrimary: false,
                                            icon: Icons.navigate_before,
                                            onTap: () {
                                              HapticFeedback.lightImpact();
                                              final prevIndex = allChapters.indexWhere((c) => c.number == widget.chapter.number - 1);
                                              if (prevIndex != -1) {
                                                Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => ChapterPage(chapter: allChapters[prevIndex])));
                                              }
                                            },
                                          ),
                                        ),
                                      if (widget.chapter.number > 1 && widget.chapter.number < allChapters.length)
                                        const SizedBox(width: 16),
                                      if (widget.chapter.number < allChapters.length)
                                        Expanded(
                                          child: ManuscriptButton(
                                            text: 'التالي',
                                            icon: Icons.navigate_next,
                                            onTap: () {
                                              HapticFeedback.lightImpact();
                                              final nextIndex = allChapters.indexWhere((c) => c.number == widget.chapter.number + 1);
                                              if (nextIndex != -1) {
                                                Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => ChapterPage(chapter: allChapters[nextIndex])));
                                              }
                                            },
                                          ),
                                        ),
                                    ],
                                  ),
                                  if (widget.chapter.number >= 8 && widget.chapter.number <= 18) ...[
                                    const SizedBox(height: 24),
                                    ManuscriptButton(
                                      text: 'دعاء الختم الشريف',
                                      icon: Icons.auto_awesome,
                                      onTap: () {
                                        final khatmIndex = allChapters.indexWhere((c) => c.number == 19);
                                        if (khatmIndex != -1) {
                                          Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => ChapterPage(chapter: allChapters[khatmIndex])));
                                        }
                                      },
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );

              }
              return const Scaffold(body: SacredLoading());
            },
          );
        }
        return const Scaffold(body: SacredLoading());
      },
    );
  }
}
