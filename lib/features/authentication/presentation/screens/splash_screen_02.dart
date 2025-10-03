import 'package:flutter/material.dart';
import '../../../../shared/constants/app_colors.dart';
import 'welcome_screen.dart';

class SplashScreen02 extends StatefulWidget {
  const SplashScreen02({super.key});

  @override
  State<SplashScreen02> createState() => _SplashScreen02State();
}

class _SplashScreen02State extends State<SplashScreen02>
    with TickerProviderStateMixin {
  late AnimationController _missionController;
  late AnimationController _iconsController;
  late AnimationController _backgroundController;
  late Animation<double> _missionAnimation;
  late Animation<double> _iconsAnimation;
  late Animation<double> _backgroundAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize animation controllers
    _missionController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _iconsController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _backgroundController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // Initialize animations
    _missionAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _missionController, curve: Curves.easeOutCubic),
    );

    _iconsAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _iconsController, curve: Curves.easeOutBack),
    );

    _backgroundAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _backgroundController, curve: Curves.easeInOut),
    );

    // Start animations
    _startAnimations();
  }

  void _startAnimations() async {
    // Start background animation first
    _backgroundController.forward();

    // Wait a bit then start mission text animation
    await Future.delayed(const Duration(milliseconds: 400));
    _missionController.forward();

    // Wait a bit then start icons animation
    await Future.delayed(const Duration(milliseconds: 800));
    _iconsController.forward();

    // Navigate to welcome screen after animations complete
    await Future.delayed(const Duration(milliseconds: 3000));
    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const WelcomeScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 800),
        ),
      );
    }
  }

  @override
  void dispose() {
    _missionController.dispose();
    _iconsController.dispose();
    _backgroundController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _backgroundAnimation,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primaryGreen,
                  AppColors.primaryGreenDark,
                  AppColors.primaryBlue,
                  AppColors.primaryBlueDark,
                ],
                stops: [0.0, 0.3, 0.7, 1.0],
              ),
            ),
            child: Stack(
              children: [
                // Background pattern
                Positioned.fill(
                  child: Opacity(
                    opacity: (_backgroundAnimation.value * 0.1).clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.primaryGreen.withValues(alpha: 0.05),
                            AppColors.primaryBlue.withValues(alpha: 0.05),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Main content
                SafeArea(
                  child: SingleChildScrollView(
                    child: Container(
                      height:
                          MediaQuery.of(context).size.height -
                          MediaQuery.of(context).padding.top -
                          MediaQuery.of(context).padding.bottom,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Mission message with animation
                            AnimatedBuilder(
                              animation: _missionAnimation,
                              builder: (context, child) {
                                return Opacity(
                                  opacity: _missionAnimation.value.clamp(
                                    0.0,
                                    1.0,
                                  ),
                                  child: Transform.translate(
                                    offset: Offset(
                                      0,
                                      30 *
                                          (1 -
                                              _missionAnimation.value.clamp(
                                                0.0,
                                                1.0,
                                              )),
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 32,
                                        vertical: 24,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.white.withValues(
                                          alpha: 0.95,
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.black.withValues(
                                              alpha: 0.2,
                                            ),
                                            blurRadius: 20,
                                            offset: const Offset(0, 10),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        children: [
                                          // Mission icon
                                          Container(
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              gradient: const LinearGradient(
                                                colors: [
                                                  AppColors.primaryGreen,
                                                  AppColors.primaryBlue,
                                                ],
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: const Icon(
                                              Icons.flag_rounded,
                                              size: 32,
                                              color: AppColors.white,
                                            ),
                                          ),
                                          const SizedBox(height: 16),

                                          // Mission text
                                          const Text(
                                            'Together, we bridge the\neducation gap in Sri Lanka.',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textPrimary,
                                              height: 1.4,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),

                            const SizedBox(height: 60),

                            // Animated icons/books
                            AnimatedBuilder(
                              animation: _iconsAnimation,
                              builder: (context, child) {
                                return Opacity(
                                  opacity: _iconsAnimation.value.clamp(
                                    0.0,
                                    1.0,
                                  ),
                                  child: Transform.scale(
                                    scale: _iconsAnimation.value.clamp(
                                      0.0,
                                      1.0,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        _buildAnimatedIcon(
                                          Icons.book_rounded,
                                          AppColors.primaryBlue,
                                          0,
                                        ),
                                        const SizedBox(width: 20),
                                        _buildAnimatedIcon(
                                          Icons.school_rounded,
                                          AppColors.primaryGreen,
                                          200,
                                        ),
                                        const SizedBox(width: 20),
                                        _buildAnimatedIcon(
                                          Icons.favorite_rounded,
                                          AppColors.purple,
                                          400,
                                        ),
                                        const SizedBox(width: 20),
                                        _buildAnimatedIcon(
                                          Icons.handshake_rounded,
                                          AppColors.primaryOrange,
                                          600,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),

                            const SizedBox(height: 80),

                            // Progress indicator
                            AnimatedBuilder(
                              animation: _iconsAnimation,
                              builder: (context, child) {
                                return Opacity(
                                  opacity: _iconsAnimation.value.clamp(
                                    0.0,
                                    1.0,
                                  ),
                                  child: Container(
                                    width: 200,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: AppColors.white.withValues(
                                        alpha: 0.3,
                                      ),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                    child: LinearProgressIndicator(
                                      backgroundColor: Colors.transparent,
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                            AppColors.white,
                                          ),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAnimatedIcon(IconData icon, Color color, int delay) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 800 + delay),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.elasticOut,
      builder: (context, value, child) {
        // Ensure value is within valid range
        final clampedValue = value.clamp(0.0, 1.0);
        return Transform.scale(
          scale: clampedValue,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(icon, size: 32, color: color),
          ),
        );
      },
    );
  }
}
