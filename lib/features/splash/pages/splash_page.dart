import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../../core/config/app_config.dart';
import '../../../core/config/demo_mode_controller.dart';
import '../../../core/services/network_service.dart';
import '../../../core/storage/app_storage.dart';
import '../../../core/storage/secure_storage.dart';
import '../../../core/storage/web_storage.dart';
import '../../../core/theme/app_colors.dart';

// Health response model
class _ServiceStatus {
  final bool ok;
  final int? latencyMs;
  final String? error;
  const _ServiceStatus({required this.ok, this.latencyMs, this.error});
}

class _HealthResult {
  final String status; // 'ok' | 'degraded' | 'down'
  final _ServiceStatus postgres;
  final _ServiceStatus redis;
  final _ServiceStatus rabbitmq;
  const _HealthResult({
    required this.status,
    required this.postgres,
    required this.redis,
    required this.rabbitmq,
  });

  bool get isOk => status == 'ok' || status == 'degraded';

  factory _HealthResult.fromJson(Map<String, dynamic> json) {
    _ServiceStatus _s(String key) {
      final s = json['services']?[key] as Map<String, dynamic>? ?? {};
      return _ServiceStatus(
        ok: s['ok'] as bool? ?? false,
        latencyMs: s['latencyMs'] as int?,
        error: s['error'] as String?,
      );
    }
    return _HealthResult(
      status: json['status'] as String? ?? 'down',
      postgres: _s('postgres'),
      redis: _s('redis'),
      rabbitmq: _s('rabbitmq'),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

enum _SplashPhase { animating, checking, ready, offline }

class _SplashPageState extends ConsumerState<SplashPage>
    with TickerProviderStateMixin {
  // Animation controllers
  late final AnimationController _bgCtrl;
  late final AnimationController _logoCtrl;
  late final AnimationController _rippleCtrl;
  late final AnimationController _textCtrl;
  late final AnimationController _offlineCtrl; // fade-in for offline panel

  late final Animation<double> _bgScale;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _rippleScale;
  late final Animation<double> _rippleOpacity;
  late final Animation<double> _textOpacity;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _offlineFade;

  _SplashPhase _phase = _SplashPhase.animating;
  _HealthResult? _health;
  int _retryCount = 0;
  bool _isRetrying = false;
  bool _noNetworkConnection = false;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _runSequence();
  }

  void _initAnimations() {
    _bgCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _bgScale = Tween<double>(begin: 1.08, end: 1.0).animate(
      CurvedAnimation(parent: _bgCtrl, curve: Curves.easeOut),
    );

    _logoCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _logoScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.12).chain(CurveTween(curve: Curves.easeOut)), weight: 70),
      TweenSequenceItem(tween: Tween(begin: 1.12, end: 1.0).chain(CurveTween(curve: Curves.easeIn)), weight: 30),
    ]).animate(_logoCtrl);
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoCtrl, curve: const Interval(0.0, 0.5, curve: Curves.easeIn)),
    );

    _rippleCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _rippleScale = Tween<double>(begin: 0.6, end: 2.2).animate(
      CurvedAnimation(parent: _rippleCtrl, curve: Curves.easeOut),
    );
    _rippleOpacity = Tween<double>(begin: 0.35, end: 0.0).animate(
      CurvedAnimation(parent: _rippleCtrl, curve: Curves.easeOut),
    );

    _textCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textCtrl, curve: Curves.easeOut),
    );
    _textSlide = Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero).animate(
      CurvedAnimation(parent: _textCtrl, curve: Curves.easeOut),
    );

    _offlineCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _offlineFade = CurvedAnimation(parent: _offlineCtrl, curve: Curves.easeOut);
  }

  Future<void> _runSequence() async {
    try {
      _bgCtrl.forward();
      await Future<void>.delayed(const Duration(milliseconds: 200));
      if (!mounted) return;
      _logoCtrl.forward();

      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      _rippleCtrl.forward();

      await Future<void>.delayed(const Duration(milliseconds: 300));
      if (!mounted) return;
      _textCtrl.forward();

      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;

      await _checkAndNavigate();
    } catch (_) {
      if (mounted) await _goToOnboardingOrLanding();
    }
  }

  Future<void> _checkAndNavigate() async {
    if (!mounted) return;

    // 1. Check stored token — if found, go home (demo or real session)
    try {
      final AppStorage storage = kIsWeb ? WebStorage() : NativeSecureStorage();
      final token = await storage.getAccessToken();
      if (token != null && token.isNotEmpty && mounted) {
        context.go('/home');
        return;
      }
    } catch (_) {}

    if (!mounted) return;

    // 2. Demo mode — skip network checks entirely
    if (ref.read(demoModeProvider)) {
      await _goToOnboardingOrLanding();
      return;
    }

    // 3. Real mode — check network connectivity first
    if (mounted) setState(() => _phase = _SplashPhase.checking);

    final isConnected = await _checkNetworkConnectivity();

    if (!mounted) return;

    if (!isConnected) {
      setState(() {
        _phase = _SplashPhase.offline;
        _noNetworkConnection = true;
      });
      _offlineCtrl.forward();
      return;
    }

    // 4. Network ok — check /api/v1/health
    final result = await _pingHealth();

    if (!mounted) return;

    if (result != null && result.isOk) {
      setState(() => _phase = _SplashPhase.ready);
      await _goToOnboardingOrLanding();
    } else {
      setState(() {
        _phase = _SplashPhase.offline;
        _health = result;
        _noNetworkConnection = false;
      });
      _offlineCtrl.forward();
    }
  }

  Future<bool> _checkNetworkConnectivity() async {
    try {
      final service = NetworkService();
      return await service.isConnected();
    } catch (e) {
      if (AppConfig.debugNetworkLogging) {
        print('[SplashPage] Network check error: $e');
      }
      return true; // Assume online if check fails
    }
  }

  Future<_HealthResult?> _pingHealth() async {
    try {
      final dio = Dio(BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: const Duration(seconds: 6),
        receiveTimeout: const Duration(seconds: 6),
      ));
      final resp = await dio.get<dynamic>('/health');
      if (resp.statusCode == 200 && resp.data != null) {
        final body = resp.data is String
            ? jsonDecode(resp.data as String) as Map<String, dynamic>
            : resp.data as Map<String, dynamic>;
        // Gateway wraps all responses in { success, data: { ... } }
        final payload = body.containsKey('data') && body['data'] is Map
            ? body['data'] as Map<String, dynamic>
            : body;
        return _HealthResult.fromJson(payload);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _goToOnboardingOrLanding() async {
    if (!mounted) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final seen = prefs.getBool('onboarding_seen') ?? false;
      if (mounted) context.go(seen ? '/landing' : '/onboarding');
    } catch (_) {
      if (mounted) context.go('/onboarding');
    }
  }

  Future<void> _retry() async {
    if (_isRetrying || !mounted) return;
    setState(() {
      _isRetrying = true;
      _retryCount++;
    });
    _offlineCtrl.reverse();

    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    setState(() => _phase = _SplashPhase.checking);

    // Check network connectivity first
    final isConnected = await _checkNetworkConnectivity();

    if (!mounted) return;

    if (!isConnected) {
      setState(() {
        _phase = _SplashPhase.offline;
        _noNetworkConnection = true;
        _isRetrying = false;
      });
      _offlineCtrl.forward(from: 0);
      return;
    }

    // Network ok — check health
    final result = await _pingHealth();
    if (!mounted) return;

    if (result != null && result.isOk) {
      setState(() => _phase = _SplashPhase.ready);
      await _goToOnboardingOrLanding();
    } else {
      setState(() {
        _phase = _SplashPhase.offline;
        _health = result;
        _noNetworkConnection = false;
        _isRetrying = false;
      });
      _offlineCtrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _logoCtrl.dispose();
    _rippleCtrl.dispose();
    _textCtrl.dispose();
    _offlineCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ── Main animated splash background ──────────────────────────
          AnimatedBuilder(
            animation: Listenable.merge([_bgCtrl, _logoCtrl, _rippleCtrl, _textCtrl]),
            builder: (ctx, _) => _buildSplashBg(),
          ),

          // ── Checking overlay (spinner) ────────────────────────────────
          if (_phase == _SplashPhase.checking)
            _buildCheckingOverlay(),

          // ── Offline panel (animated slide-up) ────────────────────────
          if (_phase == _SplashPhase.offline)
            FadeTransition(opacity: _offlineFade, child: _buildOfflinePanel()),
        ],
      ),
    );
  }

  // ─── Splash background ───────────────────────────────────────────────────
  Widget _buildSplashBg() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: AppColors.primary,
      child: Transform.scale(
        scale: _bgScale.value,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Decorative circles
            Positioned(
              top: -60, right: -60,
              child: _circle(260, 0.04),
            ),
            Positioned(
              bottom: -80, left: -80,
              child: _circle(320, 0.03),
            ),
            Positioned(
              bottom: 100, right: -30,
              child: _circle(140, 0.04),
            ),
            // Ripple rings
            Opacity(
              opacity: _rippleOpacity.value,
              child: Transform.scale(
                scale: _rippleScale.value,
                child: _ring(160, 1.5),
              ),
            ),
            Opacity(
              opacity: (_rippleOpacity.value * 1.4).clamp(0.0, 1.0),
              child: Transform.scale(
                scale: (_rippleScale.value * 0.7).clamp(0.0, 2.2),
                child: _ring(160, 2.0),
              ),
            ),
            // Logo + text
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Transform.scale(
                  scale: _logoScale.value,
                  child: Opacity(
                    opacity: _logoOpacity.value,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.18),
                            blurRadius: 32,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Image.asset(
                          'assets/images/logo.png',
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Center(
                            child: Icon(Icons.spa_outlined, color: AppColors.primary, size: 52),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                SlideTransition(
                  position: _textSlide,
                  child: FadeTransition(
                    opacity: _textOpacity,
                    child: Column(
                      children: [
                        const Text(
                          'همیار',
                          style: TextStyle(
                            fontFamily: 'Vazirmatn',
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'هر کاری داری، انجامش می‌ده',
                          style: TextStyle(
                            fontFamily: 'Vazirmatn',
                            fontSize: 14,
                            color: Colors.white.withValues(alpha: 0.75),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // Pulsing dots at bottom
            Positioned(
              bottom: 60,
              child: FadeTransition(
                opacity: _textOpacity,
                child: const _PulsingDots(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Checking overlay ────────────────────────────────────────────────────
  Widget _buildCheckingOverlay() {
    return Container(
      color: AppColors.primary.withValues(alpha: 0.85),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Colors.white,
                strokeCap: StrokeCap.round,
              ),
            ),
            SizedBox(height: 14),
            Text(
              'در حال بررسی اتصال...',
              style: TextStyle(
                fontFamily: 'Vazirmatn',
                fontSize: 13,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Offline panel ────────────────────────────────────────────────────────
  Widget _buildOfflinePanel() {
    final hasDetail = _health != null;
    final isNetworkDown = _noNetworkConnection;

    return Container(
      color: AppColors.primaryDark,
      child: SafeArea(
        child: Column(
          children: [
            // Top spacer + icon
            const Spacer(flex: 2),
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isNetworkDown ? Icons.wifi_off_rounded : Icons.cloud_off_rounded,
                color: Colors.white,
                size: 44,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isNetworkDown ? 'اتصال اینترنت قطع است' : 'اتصال به سرور ناموفق',
              style: const TextStyle(
                fontFamily: 'Vazirmatn',
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 48),
              child: Text(
                isNetworkDown
                    ? 'لطفاً اتصال اینترنت خود را بررسی کنید و دوباره تلاش کنید.'
                    : (_retryCount == 0
                        ? 'اتصال اینترنت خود را بررسی کنید یا بعداً دوباره تلاش کنید.'
                        : 'سرور در دسترس نیست. لطفاً چند لحظه صبر کنید.'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Vazirmatn',
                  fontSize: 14,
                  color: Colors.white.withValues(alpha: 0.7),
                  height: 1.6,
                ),
              ),
            ),

            // Service status cards (only shown if we got a response)
            if (hasDetail) ...[
              const SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Text(
                        'وضعیت سرویس‌ها',
                        style: TextStyle(
                          fontFamily: 'Vazirmatn',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white54,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _ServiceRow(
                      icon: Icons.storage_rounded,
                      name: 'پایگاه داده (PostgreSQL)',
                      status: _health!.postgres,
                    ),
                    const SizedBox(height: 6),
                    _ServiceRow(
                      icon: Icons.memory_rounded,
                      name: 'حافظه موقت (Redis)',
                      status: _health!.redis,
                    ),
                    const SizedBox(height: 6),
                    _ServiceRow(
                      icon: Icons.swap_horiz_rounded,
                      name: 'صف پیام (RabbitMQ)',
                      status: _health!.rabbitmq,
                    ),
                  ],
                ),
              ),
            ],

            const Spacer(flex: 2),

            // Retry button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isRetrying ? null : _retry,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                    disabledBackgroundColor: Colors.white.withValues(alpha: 0.4),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  icon: _isRetrying
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                        )
                      : const Icon(Icons.refresh_rounded, size: 20),
                  label: Text(
                    _isRetrying ? 'در حال بررسی...' : 'تلاش مجدد',
                    style: const TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),

            // Demo mode bypass button
            if (_retryCount >= 2) ...[
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => _goToOnboardingOrLanding(),
                child: Text(
                  'ادامه بدون اتصال (حالت دمو)',
                  style: TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.55),
                    decoration: TextDecoration.underline,
                    decorationColor: Colors.white.withValues(alpha: 0.55),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────
  Widget _circle(double size, double alpha) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: alpha),
        ),
      );

  Widget _ring(double size, double width) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: width),
        ),
      );
}

// ─── Service row widget ───────────────────────────────────────────────────────

class _ServiceRow extends StatelessWidget {
  final IconData icon;
  final String name;
  final _ServiceStatus status;

  const _ServiceRow({
    required this.icon,
    required this.name,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          // Status dot
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: status.ok ? const Color(0xFF22C55E) : const Color(0xFFEF4444),
            ),
          ),
          const SizedBox(width: 10),
          // Service name
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                fontFamily: 'Vazirmatn',
                fontSize: 13,
                color: Colors.white,
              ),
            ),
          ),
          // Latency or error badge
          if (status.ok && status.latencyMs != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF22C55E).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${status.latencyMs}ms',
                style: const TextStyle(
                  fontFamily: 'Vazirmatn',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF22C55E),
                ),
              ),
            )
          else if (!status.ok)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'آفلاین',
                style: TextStyle(
                  fontFamily: 'Vazirmatn',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFEF4444),
                ),
              ),
            ),
          const SizedBox(width: 4),
          // Service icon
          Icon(icon, color: Colors.white54, size: 16),
        ],
      ),
    );
  }
}

// ─── Pulsing dots (unchanged) ─────────────────────────────────────────────────

class _PulsingDots extends StatefulWidget {
  const _PulsingDots();
  @override
  State<_PulsingDots> createState() => _PulsingDotsState();
}

class _PulsingDotsState extends State<_PulsingDots> with TickerProviderStateMixin {
  final List<AnimationController> _controllers = [];
  final List<Animation<double>> _anims = [];

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < 3; i++) {
      final ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
      final anim = Tween<double>(begin: 0.4, end: 1.0)
          .animate(CurvedAnimation(parent: ctrl, curve: Curves.easeInOut));
      _controllers.add(ctrl);
      _anims.add(anim);
      Future<void>.delayed(Duration(milliseconds: i * 160), () {
        if (mounted) ctrl.repeat(reverse: true);
      });
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        return AnimatedBuilder(
          animation: _anims[i],
          builder: (_, __) => Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: _anims[i].value),
            ),
          ),
        );
      }),
    );
  }
}
