import 'package:flutter/material.dart';
import '../painters/custom_painters.dart';

/// A premium Al-Andalus "Clean Manuscript" Frame.
/// Features a rectangular aesthetic with high-contrast typography and subtle borders.
class IslamicOrnamentalFrame extends StatelessWidget {
  final double borderThickness;
  final Color? borderColor;
  final Color panelColor;
  final bool showGlow;
  final double borderRadius;
  final Widget? child;
  final double padding;

  const IslamicOrnamentalFrame({
    super.key,
    this.borderThickness = 1.0,
    this.borderColor,
    this.showGlow = false,
    this.borderRadius = 4,
    this.panelColor = const Color(0xFFD6C5A1), // Warm Aged Parchment
    this.child,
    this.padding = 32.0,
  });

  @override
  Widget build(BuildContext context) {
    const charcoal = Color(0xFF21130D);
    const goldAccent = Color(0xFFC5A059); // Antique Gold
    
    return Stack(
      children: [
        Container(
          width: double.infinity, // يضمن أخذ العرض الكامل للشاشة
          decoration: BoxDecoration(
            color: panelColor,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: borderColor ?? goldAccent.withValues(alpha: 0.3),
              width: borderThickness,
            ),
            boxShadow: [
              if (showGlow)
                BoxShadow(
                  color: goldAccent.withValues(alpha: 0.08),
                  blurRadius: 40,
                  spreadRadius: 0,
                  offset: const Offset(0, 20),
                ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: CustomPaint(
              painter: IslamicGeometricBG(color: goldAccent),
              child: Padding(
                padding: EdgeInsets.all(padding),
                child: child ?? const SizedBox.shrink(),
              ),
            ),
          ),
        ),
        // Tezhip Corner Accents
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: TezhipBorderPainter(color: goldAccent.withValues(alpha: 0.5)),
            ),
          ),
        ),
      ],
    );
  }
}

/// A sophisticated widget to render Arabic text with keyword coloring.
class ColoredTashkeelText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final Color? tashkeelColor; // Kept for API compatibility but unused
  final TextAlign textAlign;

  const ColoredTashkeelText({
    super.key,
    required this.text,
    required this.style,
    this.tashkeelColor,
    this.textAlign = TextAlign.center,
  });

  @override
  Widget build(BuildContext context) {
    // Manuscript-inspired Palette (Historical Authenticity + UI/UX Harmony)
    const Color allahColor = Color(0xFFA12D2E); // Sacred Cinnabar (Manuscript Red)
    const Color muhammadColor = Color(0xFF2E5A27); // Deep Malachite (Sacred Green)
    
    // Create a list of text spans
    final List<TextSpan> spans = [];
    
    // Regular expression to find keywords: اللهم, الله, محمد, دعاء الختم
    // We use a more robust regex that accounts for optional Arabic diacritics (tashkeel) and kashida.
    // We also handle different forms of Alif (ا, أ, إ, ٱ).
    const String t = r'[\u064B-\u065F\u0670\u0640]*'; // Tashkeel, small alif, and Kashida
    final RegExp regex = RegExp(
      '([اأإٱ]?${t}ل${t}ل${t}ه${t}م${t}?|م${t}ح${t}م${t}د${t}|دعاء الختم)',
      caseSensitive: false,
    );

    int lastMatchEnd = 0;
    final matches = regex.allMatches(text);

    if (matches.isEmpty) {
      return Text(
        text,
        textAlign: textAlign,
        style: style,
      );
    }

    for (final match in matches) {
      // Add text before the match
      if (match.start > lastMatchEnd) {
        spans.add(TextSpan(
          text: text.substring(lastMatchEnd, match.start),
          style: style,
        ));
      }

      final String matchedText = match.group(0)!;
      // Strip tashkeel and kashida for clean comparison
      final String plainText = matchedText.replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '');
      // Strip all forms of Alif for a unified root comparison
      final String rootText = plainText.replaceAll(RegExp(r'[اأإٱ]'), '');
      
      // Determine style based on the matched word
      if (rootText == 'لله' || rootText == 'للهم' || plainText == 'الله' || plainText == 'اللهم') {
        spans.add(TextSpan(
          text: matchedText,
          style: style.copyWith(
            color: allahColor,
            fontWeight: FontWeight.bold,
          ),
        ));
      } else if (plainText == 'محمد') {
        spans.add(TextSpan(
          text: matchedText,
          style: style.copyWith(
            color: muhammadColor,
            fontWeight: FontWeight.bold,
          ),
        ));
      } else if (plainText == 'دعاء الختم') {
        spans.add(TextSpan(
          text: matchedText,
          style: style.copyWith(
            fontSize: (style.fontSize ?? 24) * 1.25,
            fontWeight: FontWeight.bold,
          ),
        ));
      }

      lastMatchEnd = match.end;
    }

    // Add remaining text after the last match
    if (lastMatchEnd < text.length) {
      spans.add(TextSpan(
        text: text.substring(lastMatchEnd),
        style: style,
      ));
    }

    return Text.rich(
      TextSpan(children: spans),
      textAlign: textAlign,
      style: style,
    );
  }
}

/// A sophisticated loading indicator for the Sacred experience.
class SacredLoading extends StatefulWidget {
  final Color? color;
  const SacredLoading({super.key, this.color});

  @override
  State<SacredLoading> createState() => _SacredLoadingState();
}

class _SacredLoadingState extends State<SacredLoading> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const charcoal = Color(0xFF21130D);
    final themeColor = widget.color ?? charcoal;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RotationTransition(
            turns: _controller,
            child: SizedBox(
              width: 50,
              height: 50,
              child: CustomPaint(
                painter: TinyStarPainter(color: themeColor.withValues(alpha: 0.2)),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'جاري التحميل...',
            style: TextStyle(
              fontFamily: 'Rabat',
              fontSize: 18,
              color: themeColor.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}

/// A premium Al-Andalus Divider.
class SacredDivider extends StatelessWidget {
  final Color? color;
  final double width;
  const SacredDivider({
    super.key, 
    this.color,
    this.width = double.infinity,
  });

  @override
  Widget build(BuildContext context) {
    const charcoal = Color(0xFF21130D);
    const goldAccent = Color(0xFFC5A059);
    final dividerColor = color ?? goldAccent;
    
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 0.8,
              color: dividerColor.withValues(alpha: 0.3),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: dividerColor.withValues(alpha: 0.6),
                shape: BoxShape.circle,
                border: Border.all(color: charcoal.withValues(alpha: 0.1), width: 0.5),
                boxShadow: [
                  BoxShadow(color: goldAccent.withValues(alpha: 0.2), blurRadius: 4),
                ],
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 0.8,
              color: dividerColor.withValues(alpha: 0.3),
            ),
          ),
        ],
      ),
    );
  }
}

/// A high-end Manuscript Button.
class ManuscriptButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final bool isPrimary;
  final IconData? icon;

  const ManuscriptButton({
    super.key,
    required this.text,
    required this.onTap,
    this.isPrimary = true,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    const charcoal = Color(0xFF21130D);
    const parchment = Color(0xFFD6C5A1);
    const goldAccent = Color(0xFFC5A059);

    return Material(
      color: isPrimary ? charcoal : Colors.transparent,
      borderRadius: BorderRadius.circular(4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: isPrimary ? goldAccent.withValues(alpha: 0.5) : charcoal,
              width: 1.2,
            ),
            boxShadow: [
              if (isPrimary)
                BoxShadow(
                  color: goldAccent.withValues(alpha: 0.1),
                  blurRadius: 8,
                  spreadRadius: -2,
                ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, color: isPrimary ? goldAccent : charcoal, size: 20),
                const SizedBox(width: 12),
              ],
              Text(
                text,
                style: TextStyle(
                  color: isPrimary ? parchment : charcoal,
                  fontFamily: 'Rabat',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
