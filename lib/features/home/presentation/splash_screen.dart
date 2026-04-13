import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../shared/painters/custom_painters.dart';
import '../../../shared/widgets/custom_widgets.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.98, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.8, curve: Curves.easeOut),
      ),
    );

    _controller.forward();
    
    Timer(const Duration(milliseconds: 3500), () {
      HapticFeedback.lightImpact();
      Navigator.of(context).pushReplacementNamed('/index');
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const charcoal = Color(0xFF21130D);
    const parchment = Color(0xFFD6C5A1);
    const sacredRed = Color(0xFF912C21); // أحمر المخطوطات
    const sacredGreen = Color(0xFF2E5A27); // أخضر روحاني

    return Scaffold(
      backgroundColor: parchment,
      body: Stack(
        children: [
          // Background Geometry Pattern
          Positioned.fill(
            child: Opacity(
              opacity: 0.03,
              child: CustomPaint(painter: IslamicGeometricBG(color: charcoal)),
            ),
          ),
          
          Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return FadeTransition(
                  opacity: _fadeAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: IslamicOrnamentalFrame(
                        showGlow: true,
                        panelColor: parchment,
                        borderThickness: 2.0,
                        borderColor: charcoal.withValues(alpha: 0.3),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // البسملة بالأحمر المخطوطي كبداية مباركة
                            const Text(
                              'بِسْمِ اللهِ الرَّحْمَنِ الرَّحِيمِ',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 28,
                                color: sacredRed,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Rabat',
                                height: 1.5,
                              ),
                            ),
                            const SacredDivider(width: 140, color: charcoal),
                            
                            // اسم الكتاب بالبني الداكن الفخم
                            const Text(
                              'دَلائِلُ الْخَيْرَاتِ وَشَوارِقُ الأَنْوارِ',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color: charcoal,
                                fontFamily: 'Rabat',
                                height: 1.4,
                              ),
                            ),
                            
                            // تكملة العنوان بالأحمر المخطوطي
                            const Text(
                              'فِي الصَّلَاةِ عَلَى النَّبِيِّ الْمُخْتَارِ',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 24,
                                color: sacredRed,
                                fontWeight: FontWeight.w500,
                                fontFamily: 'Rabat',
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 16),
                            
                            // الصلاة على النبي بالأخضر الروحاني
                            const Text(
                              'صَلَّى اللهُ عَلَيْهِ وَسَلَّمَ',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 20,
                                color: sacredGreen,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Rabat',
                                height: 1.8,
                              ),
                            ),
                            const SizedBox(height: 40),
                            
                            // تفاصيل المؤلف في إطار بسيط
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                              decoration: BoxDecoration(
                                border: Border.all(color: charcoal.withValues(alpha: 0.15), width: 1.5),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Column(
                                children: [
                                  const Text(
                                    'لِلإِمَامِ سِيدِي مُحَمَّدِ بْنِ سُلَيْمَانَ الْجَزُولِيِّ',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: charcoal,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Rabat',
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  // جملة الترحم بالأخضر الهادئ
                                  Text(
                                    'رَحِمَهُ اللهُ تَعَالَى',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: sacredGreen.withValues(alpha: 0.8),
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Rabat',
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
                );
              },
            ),
          ),
          
          // Bottom loading indicator
          Positioned(
            bottom: 80,
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Center(
                child: SizedBox(
                  width: 60,
                  height: 1,
                  child: LinearProgressIndicator(
                    backgroundColor: charcoal.withValues(alpha: 0.05),
                    color: charcoal.withValues(alpha: 0.2),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
