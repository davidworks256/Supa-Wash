import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app.dart';
import '../../providers/auth_vm.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dims.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _controller.forward().then((_) {
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(
        context.read<AuthVM>().signedIn ? Routes.shell : Routes.signIn,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.splashTop,
              AppColors.splashMid,
              AppColors.splashBottom,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 2),
              const Icon(
                Icons.local_laundry_service_rounded,
                size: 92,
                color: AppColors.primary,
              ),
              const SizedBox(height: AppDims.lg),
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Colors.white, Colors.white],
                ).createShader(bounds),
                child: Text(
                  'SupaWash',
                  style: text.displaySmall?.copyWith(
                    fontSize: 36,
                    shadows: const [
                      Shadow(
                        color: AppColors.primaryPressed,
                        blurRadius: 0,
                        offset: Offset(2.5, 2.5),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppDims.xs),
              Text(
                'FRESHNESS, DELIVERED',
                style: text.labelSmall?.copyWith(
                  color: AppColors.ink,
                  letterSpacing: 2.4,
                ),
              ),
              const Spacer(flex: 3),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppDims.xxxl),
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 320),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.5),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(170),
                      bottom: Radius.circular(AppDims.card),
                    ),
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.asset(
                    'assets/images/splash_hero.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox(height: 280),
                  ),
                ),
              ),
              const Spacer(flex: 2),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 48),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppDims.pill),
                  child: SizedBox(
                    height: 14,
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, _) => LinearProgressIndicator(
                        minHeight: 14,
                        value: _controller.value,
                        backgroundColor: Colors.white.withValues(alpha: 0.6),
                        valueColor: const AlwaysStoppedAnimation(
                          AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppDims.md),
              Text('Loading ...', style: text.titleMedium),
              const SizedBox(height: AppDims.sm),
              Text(
                'SUPAWASH • 100% ECO-FRESH GUARANTEED',
                style: text.bodySmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AppDims.xxl),
            ],
          ),
        ),
      ),
    );
  }
}
