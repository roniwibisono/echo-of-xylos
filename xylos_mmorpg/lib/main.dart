/// Xylos MMORPG — main entry point
/// Boot order: Flutter → Nakama init → LocalDB → Splash → Auth Gate → Game
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:xylos_mmorpg/core/constant/app_colors.dart';
import 'package:xylos_mmorpg/core/constant/app_spacing.dart';
import 'package:xylos_mmorpg/core/constant/app_typography.dart';
import 'package:xylos_mmorpg/core/config/game_config.dart';
import 'package:xylos_mmorpg/core/services/nakama_service.dart';
import 'package:xylos_mmorpg/core/services/audio_manager.dart';
import 'package:xylos_mmorpg/core/di/providers.dart';
import 'package:xylos_mmorpg/data/local/game_database.dart';
import 'package:xylos_mmorpg/data/models/player_data.dart';
import 'package:xylos_mmorpg/data/repositories/race_repository.dart';
import 'package:xylos_mmorpg/data/repositories/faction_repository.dart';
import 'package:xylos_mmorpg/data/repositories/skill_repository.dart';
import 'package:xylos_mmorpg/ui_overlay/screens/login_screen.dart';
import 'package:xylos_mmorpg/ui_overlay/screens/character_creation_screen.dart';
import 'package:xylos_mmorpg/ui_overlay/screens/game_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
    DeviceOrientation.portraitUp,
  ]);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.backgroundPrimary,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  // Nakama client initialized before runApp (no await needed — just setup)
  NakamaService.instance.init();

  runApp(
    const ProviderScope(
      child: XylosMmorpgApp(),
    ),
  );
}

class XylosMmorpgApp extends ConsumerStatefulWidget {
  const XylosMmorpgApp({super.key});

  @override
  ConsumerState<XylosMmorpgApp> createState() => _XylosMmorpgAppState();
}

class _XylosMmorpgAppState extends ConsumerState<XylosMmorpgApp> {
  bool _booted = false;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    // Local DB
    await GameDatabase.instance.init();

    // Load repositories (in-memory — instant)
    ref.read(raceRepositoryProvider).races;
    ref.read(factionRepositoryProvider).factions;
    await ref.read(skillRepositoryProvider).loadSkills();

    // Audio
    await AudioManager.instance.init();

    // Restore session if cached
    final token = GameDatabase.instance.getSessionToken();
    // (token restoration from Nakama device auth can go here in production)

    if (mounted) setState(() => _booted = true);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Xylos MMORPG',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.backgroundPrimary,
        colorScheme: ColorScheme.dark(
          primary: AppColors.info,
          secondary: AppColors.factionArcanumSeekers,
          surface: AppColors.backgroundSecondary,
          error: AppColors.danger,
        ),
        fontFamily: 'Inter',
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.backgroundSecondary,
          elevation: 0,
          titleTextStyle: TextStyle(
            fontFamily: 'Orbitron',
            fontSize: 16,
            color: AppColors.textPrimary,
            letterSpacing: 1,
          ),
          iconTheme: IconThemeData(color: AppColors.textSecondary),
        ),
      ),
      home: _booted ? const _AuthGate() : const _SplashScreen(),
    );
  }
}

// ── Splash ────────────────────────────────────────────────────
class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('XYLOS', style: TextStyle(
            fontFamily: 'Orbitron', fontSize: 36, fontWeight: FontWeight.bold,
            color: AppColors.info, letterSpacing: 6,
          )),
          SizedBox(height: 16),
          SizedBox(width: 24, height: 24,
            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.info)),
        ]),
      ),
    );
  }
}

// ── Auth Gate ─────────────────────────────────────────────────
class _AuthGate extends ConsumerWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAuth = ref.watch(isAuthenticatedProvider);

    if (!isAuth) {
      return LoginScreen(
        onLoginSuccess: () {
          // After login, check if character exists
          final player = GameDatabase.instance.getPlayerData();
          if (player != null) {
            ref.read(playerDataProvider.notifier).state = player;
            ref.read(isAuthenticatedProvider.notifier).state = true;
          } else {
            ref.read(isAuthenticatedProvider.notifier).state = true;
          }
        },
      );
    }

    return const _MainMenuGate();
  }
}

// ── Main Menu Gate ────────────────────────────────────────────
class _MainMenuGate extends ConsumerWidget {
  const _MainMenuGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(playerDataProvider);

    if (player != null) {
      return GameScreen(playerData: player);
    }

    // Check local DB
    final localPlayer = GameDatabase.instance.getPlayerData();
    if (localPlayer != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(playerDataProvider.notifier).state = localPlayer;
      });
      return const _SplashScreen();
    }

    // No character — go to creation
    return CharacterCreationScreen(
      onCharacterCreated: (PlayerData newPlayer) async {
        await GameDatabase.instance.savePlayerData(newPlayer);
        ref.read(playerDataProvider.notifier).state = newPlayer;
      },
    );
  }
}

// ── Main Menu ─────────────────────────────────────────────────
class MainMenuScreen extends ConsumerWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(playerDataProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background
          CustomPaint(painter: _StarfieldPainter()),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(),
                  const Center(
                    child: Column(children: [
                      _LogoWidget(),
                      SizedBox(height: AppSpacing.lg),
                    ]),
                  ),
                  const Spacer(),
                  if (player != null)
                    _MenuButton(
                      text: 'CONTINUE AS ${player.username.toUpperCase()}',
                      icon: Icons.play_arrow,
                      color: AppColors.success,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => GameScreen(playerData: player)),
                      ),
                    ),
                  const SizedBox(height: AppSpacing.md),
                  _MenuButton(
                    text: 'NEW CHARACTER',
                    icon: Icons.person_add,
                    color: AppColors.info,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CharacterCreationScreen(
                          onCharacterCreated: (p) async {
                            await GameDatabase.instance.savePlayerData(p);
                            ref.read(playerDataProvider.notifier).state = p;
                            if (context.mounted) Navigator.of(context).pop();
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _MenuButton(
                    text: 'LEADERBOARD',
                    icon: Icons.leaderboard,
                    color: AppColors.warning,
                    isOutlined: true,
                    onTap: () {},
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  Center(child: Text('v0.1.0 Alpha — Echo of Xylos', style: AppTypography.caption)),
                  const SizedBox(height: AppSpacing.md),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoWidget extends StatelessWidget {
  const _LogoWidget();

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Container(
        width: 100, height: 100,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.info.withValues(alpha: 0.1),
          border: Border.all(color: AppColors.info.withValues(alpha: 0.4), width: 2),
          boxShadow: [BoxShadow(color: AppColors.info.withValues(alpha: 0.2), blurRadius: 30)],
        ),
        child: const Center(child: Text('X', style: TextStyle(
            fontFamily: 'Orbitron', fontSize: 52,
            fontWeight: FontWeight.bold, color: AppColors.info))),
      ),
      const SizedBox(height: AppSpacing.lg),
      Text('XYLOS MMORPG', style: AppTypography.titleXL.copyWith(letterSpacing: 5)),
      const SizedBox(height: AppSpacing.sm),
      Text('Flutter • Flame • Nakama', style: AppTypography.bodySecondary),
    ]);
  }
}

class _MenuButton extends StatefulWidget {
  final String text;
  final IconData icon;
  final Color color;
  final bool isOutlined;
  final VoidCallback onTap;

  const _MenuButton({
    required this.text, required this.icon,
    required this.color, required this.onTap,
    this.isOutlined = false,
  });

  @override
  State<_MenuButton> createState() => _MenuButtonState();
}

class _MenuButtonState extends State<_MenuButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp:   (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg, vertical: AppSpacing.lg),
        transform: _pressed ? (Matrix4.identity()..scale(0.97)) : Matrix4.identity(),
        transformAlignment: Alignment.center,
        decoration: BoxDecoration(
          color: widget.isOutlined
              ? Colors.transparent
              : widget.color.withValues(alpha: _pressed ? 0.3 : 0.15),
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          border: Border.all(
            color: widget.color.withValues(alpha: widget.isOutlined ? 0.4 : 0.5),
            width: 1.5,
          ),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(widget.icon, color: widget.color, size: 22),
          const SizedBox(width: AppSpacing.md),
          Text(widget.text, style: AppTypography.button.copyWith(
              color: widget.color, fontSize: 15, letterSpacing: 1.5)),
        ]),
      ),
    );
  }
}

class _StarfieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x224DA3FF);
    final r = _DotRng();
    for (int i = 0; i < 80; i++) {
      final x = r.next() * size.width;
      final y = r.next() * size.height;
      canvas.drawCircle(Offset(x, y), r.next() * 1.5, paint);
    }
    // Grid lines
    final grid = Paint()..color = const Color(0x08AABBCC)..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 50) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y < size.height; y += 50) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

// Simple deterministic pseudo-random for the painter (no dart:math needed)
class _DotRng {
  int _s = 42;
  double next() {
    _s = (_s * 1664525 + 1013904223) & 0xFFFFFFFF;
    return (_s & 0xFFFF) / 0xFFFF;
  }
}
