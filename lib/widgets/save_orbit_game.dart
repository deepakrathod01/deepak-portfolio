import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

class _Bullet {
  double x;
  double y;
  final double vx;
  final double vy;
  final bool isEnemy;
  final Color color;
  final double radius;

  _Bullet({
    required this.x,
    required this.y,
    this.vx = 0,
    required this.vy,
    required this.isEnemy,
    required this.color,
    this.radius = 5.0,
  });
}

class _Alien {
  double x;
  double y;
  double vx;
  double vy;
  int hp;
  final int maxHp;
  final bool isBoss;
  final Color color;
  int shootCooldown;

  _Alien({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.hp,
    required this.maxHp,
    this.isBoss = false,
    required this.color,
    this.shootCooldown = 50,
  });
}

class _HitSpark {
  double x;
  double y;
  double vx;
  double vy;
  double life;
  final Color color;

  _HitSpark({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.life,
    required this.color,
  });
}

/// 3-Lap Astronaut-vs-Aliens Shooter ("SAVE DEEPAK'S ORBIT"):
/// - Astronaut holds a plasma gun & fires bullets at Aliens (wrapped in RepaintBoundary)
/// - Full controls: Drag/Mouse + Arrow/WASD + Fire Burst + Dash/Shield + on-screen Arcade Pad
/// - Commander Deepak (bigger & stronger Astronaut) revives you & fires twin plasma cannons!
class SaveOrbitGame extends StatefulWidget {
  final VoidCallback onVictory;
  final VoidCallback onAbandon;

  const SaveOrbitGame({
    super.key,
    required this.onVictory,
    required this.onAbandon,
  });

  @override
  State<SaveOrbitGame> createState() => _SaveOrbitGameState();
}

class _SaveOrbitGameState extends State<SaveOrbitGame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop;
  final FocusNode _focusNode = FocusNode();
  final math.Random _rng = math.Random();

  double _playerX = 0.5;
  final double _playerY = 0.80;
  int _hp = 3;
  final int _maxHp = 3;
  int _score = 0;

  int _lap = 1; // 1 = Easy, 2 = Medium, 3 = Boss
  bool _deepakRevived = false;
  bool _deepakActive = false;
  bool _awaitingHelpChoice = false;
  int _reviveBannerTicks = 0;
  bool _victory = false;
  bool _pausedForExit = false;

  int _tickCount = 0;
  int _invulnTicks = 0;
  int _dashCooldown = 0;
  bool _moveLeft = false;
  bool _moveRight = false;

  final List<_Bullet> _bullets = [];
  final List<_Alien> _aliens = [];
  final List<_HitSpark> _sparks = [];

  @override
  void initState() {
    super.initState();
    _spawnLap(1);
    _loop = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..addListener(_onFrame);
    _loop.repeat();
  }

  void _spawnLap(int lap) {
    _lap = lap;
    _aliens.clear();
    _bullets.clear();

    if (lap == 1) {
      for (int i = 0; i < 6; i++) {
        _aliens.add(
          _Alien(
            x: 0.14 + i * 0.14,
            y: 0.15 + (i % 2) * 0.08,
            vx: (i.isEven ? 1 : -1) * 0.0025,
            vy: 0.0004,
            hp: 2,
            maxHp: 2,
            color: AppTheme.emerald,
            shootCooldown: 80 + i * 16,
          ),
        );
      }
    } else if (lap == 2) {
      for (int i = 0; i < 8; i++) {
        _aliens.add(
          _Alien(
            x: 0.10 + (i % 4) * 0.24,
            y: 0.13 + (i ~/ 4) * 0.11,
            vx: (i.isEven ? 1 : -1) * 0.0042,
            vy: 0.0006,
            hp: 3,
            maxHp: 3,
            color: AppTheme.amber,
            shootCooldown: 55 + i * 12,
          ),
        );
      }
    } else {
      // Boss Level: Alien Overlord
      _aliens.add(
        _Alien(
          x: 0.5,
          y: 0.21,
          vx: 0.0040,
          vy: 0.0,
          hp: 32,
          maxHp: 32,
          isBoss: true,
          color: AppTheme.magenta,
          shootCooldown: 38,
        ),
      );
    }
  }

  void _fireBurst() {
    if (_victory || _pausedForExit) return;
    // Easy wide spread burst from astronaut's plasma gun
    for (final vx in [-0.004, 0.0, 0.004]) {
      _bullets.add(
        _Bullet(
          x: _playerX + 0.02,
          y: _playerY - 0.05,
          vx: vx,
          vy: -0.026,
          isEnemy: false,
          color: AppTheme.cyan,
          radius: 5.5,
        ),
      );
    }
  }

  void _triggerDash() {
    if (_dashCooldown > 0 || _victory || _pausedForExit) return;
    setState(() {
      _invulnTicks = 45;
      _dashCooldown = 140;
      _spawnSparks(_playerX, _playerY, AppTheme.cyan, 14);
    });
  }

  void _onFrame() {
    if (!mounted || _victory || _pausedForExit || _awaitingHelpChoice) return;

    _tickCount++;
    if (_invulnTicks > 0) _invulnTicks--;
    if (_dashCooldown > 0) _dashCooldown--;

    if (_reviveBannerTicks > 0) {
      _reviveBannerTicks--;
      setState(() {});
      return;
    }

    if (_moveLeft) _playerX = (_playerX - 0.016).clamp(0.08, 0.92);
    if (_moveRight) _playerX = (_playerX + 0.016).clamp(0.08, 0.92);

    // Easy rapid auto-fire from Astronaut's gun every 9 ticks
    if (_tickCount % 9 == 0) {
      _bullets.add(
        _Bullet(
          x: _playerX + 0.02,
          y: _playerY - 0.05,
          vy: -0.025,
          isEnemy: false,
          color: AppTheme.cyan,
          radius: 5.2,
        ),
      );

      // Commander Deepak (bigger & stronger Astronaut) fires heavy twin plasma cannons!
      if (_deepakActive) {
        final deepakX = (_playerX - 0.14).clamp(0.06, 0.86);
        for (final dx in [-0.02, 0.02]) {
          _bullets.add(
            _Bullet(
              x: deepakX + dx,
              y: _playerY - 0.05,
              vx: dx * 0.12,
              vy: -0.027,
              isEnemy: false,
              color: AppTheme.amber,
              radius: 6.2,
            ),
          );
        }
      }
    }

    for (int i = _bullets.length - 1; i >= 0; i--) {
      final b = _bullets[i];
      b.x += b.vx;
      b.y += b.vy;
      if (b.y < -0.05 || b.y > 1.05 || b.x < -0.05 || b.x > 1.05) {
        _bullets.removeAt(i);
      }
    }

    for (final a in _aliens) {
      a.x += a.vx;
      a.y += a.vy;
      final margin = a.isBoss ? 0.14 : 0.07;
      if (a.x < margin || a.x > 1.0 - margin) {
        a.vx = -a.vx;
        a.x = a.x.clamp(margin, 1.0 - margin);
      }
      if (!a.isBoss && a.y > 0.62) {
        a.y = 0.14;
      }

      a.shootCooldown--;
      if (a.shootCooldown <= 0) {
        if (a.isBoss) {
          a.shootCooldown = 38;
          for (final vx in [-0.0045, 0.0, 0.0045]) {
            _bullets.add(
              _Bullet(
                x: a.x,
                y: a.y + 0.05,
                vx: vx,
                vy: 0.010,
                isEnemy: true,
                color: const Color(0xFFFF4D6D),
                radius: 5.0,
              ),
            );
          }
        } else {
          a.shootCooldown = _lap == 1 ? 110 : 70;
          _bullets.add(
            _Bullet(
              x: a.x,
              y: a.y + 0.03,
              vy: _lap == 1 ? 0.008 : 0.0105,
              isEnemy: true,
              color: const Color(0xFFFF4D6D),
              radius: 4.5,
            ),
          );
        }
      }
    }

    // Generous hitboxes so bullets feel crisp and easy to land
    for (int bi = _bullets.length - 1; bi >= 0; bi--) {
      final b = _bullets[bi];
      if (b.isEnemy) continue;

      bool hit = false;
      for (int ai = _aliens.length - 1; ai >= 0; ai--) {
        final a = _aliens[ai];
        final hitR = a.isBoss ? 0.105 : 0.056;
        if ((b.x - a.x).abs() < hitR && (b.y - a.y).abs() < hitR) {
          a.hp--;
          hit = true;
          _spawnSparks(b.x, b.y, a.color, 5);
          if (a.hp <= 0) {
            _score += a.isBoss ? 500 : 100;
            _spawnSparks(a.x, a.y, a.color, a.isBoss ? 30 : 14);
            _aliens.removeAt(ai);
          }
          break;
        }
      }
      if (hit) _bullets.removeAt(bi);
    }

    if (_invulnTicks == 0) {
      for (int bi = _bullets.length - 1; bi >= 0; bi--) {
        final b = _bullets[bi];
        if (!b.isEnemy) continue;
        if ((b.x - _playerX).abs() < 0.042 && (b.y - _playerY).abs() < 0.042) {
          _bullets.removeAt(bi);
          _damagePlayer();
          break;
        }
      }
    }

    for (int i = _sparks.length - 1; i >= 0; i--) {
      final s = _sparks[i];
      s.x += s.vx;
      s.y += s.vy;
      s.life -= 0.045;
      if (s.life <= 0) _sparks.removeAt(i);
    }

    if (_aliens.isEmpty) {
      if (_lap < 3) {
        _spawnLap(_lap + 1);
      } else {
        _victory = true;
      }
    }

    setState(() {});
  }

  void _damagePlayer() {
    _hp--;
    _invulnTicks = 40;
    _spawnSparks(_playerX, _playerY, const Color(0xFFFF4D6D), 12);

    if (_hp <= 0) {
      if (!_deepakRevived) {
        // Pause and let the player choose: Ask Deepak for Help or Die
        _hp = 0;
        _awaitingHelpChoice = true;
      } else {
        // If hit again after Deepak already joined, keep fighting or die
        _hp = 0;
        _awaitingHelpChoice = true;
      }
    }
  }

  void _callDeepakForHelp() {
    setState(() {
      _awaitingHelpChoice = false;
      _deepakRevived = true;
      _deepakActive = true;
      _hp = _maxHp;
      _invulnTicks = 85;
      _reviveBannerTicks = 140;
      _bullets.removeWhere((b) => b.isEnemy);
    });
  }

  void _spawnSparks(double x, double y, Color color, int count) {
    for (int i = 0; i < count; i++) {
      final angle = _rng.nextDouble() * 2 * math.pi;
      final speed = 0.004 + _rng.nextDouble() * 0.012;
      _sparks.add(
        _HitSpark(
          x: x,
          y: y,
          vx: math.cos(angle) * speed,
          vy: math.sin(angle) * speed,
          life: 1.0,
          color: color,
        ),
      );
    }
  }

  Future<void> _confirmExit() async {
    setState(() => _pausedForExit = true);
    final abandon = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.84),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: AppTheme.glassCard(
              borderColor: const Color(0xFFFF4D6D),
              glowColor: const Color(0xFFFF4D6D),
              opacity: 0.96,
              borderRadius: 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ABANDON TIMELINE?',
                  style: AppTheme.mono(
                    size: 11,
                    color: const Color(0xFFFF4D6D),
                    weight: FontWeight.w700,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Deepak\'s Orbit Will Be Lost',
                  style: AppTheme.heading(size: 22),
                ),
                const SizedBox(height: 10),
                const Text(
                  'If you exit without saving Deepak\'s Orbit, this timeline collapses into empty space until you refresh.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: const Text(
                        'Stay & Fight',
                        style: TextStyle(color: AppTheme.cyan),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF4D6D),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: const Text(
                        'Don\'t Save',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (!mounted) return;
    if (abandon == true) {
      widget.onAbandon();
    } else {
      setState(() => _pausedForExit = false);
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobile(context);
    final lapLabel = switch (_lap) {
      1 => 'LAP 1 // EASY (ALIEN SCOUTS)',
      2 => 'LAP 2 // MEDIUM (VOID HUNTERS)',
      _ => 'LAP 3 // BOSS: ALIEN OVERLORD',
    };

    final boss = _aliens.where((a) => a.isBoss).firstOrNull;

    return KeyboardListener(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: (event) {
        final isDown = event is KeyDownEvent || event is KeyRepeatEvent;
        if (event.logicalKey == LogicalKeyboardKey.arrowLeft ||
            event.logicalKey == LogicalKeyboardKey.keyA) {
          _moveLeft = isDown;
        } else if (event.logicalKey == LogicalKeyboardKey.arrowRight ||
            event.logicalKey == LogicalKeyboardKey.keyD) {
          _moveRight = isDown;
        } else if (isDown && event.logicalKey == LogicalKeyboardKey.space) {
          _fireBurst();
        } else if (isDown &&
            (event.logicalKey == LogicalKeyboardKey.shiftLeft ||
                event.logicalKey == LogicalKeyboardKey.shiftRight)) {
          _triggerDash();
        }
      },
      child: Container(
        color: AppTheme.voidBg.withValues(alpha: 0.94),
        child: Stack(
          children: [
            // RepaintBoundary-isolated Astronaut vs Aliens Arena
            Positioned.fill(
              child: GestureDetector(
                onTap: _fireBurst,
                onHorizontalDragUpdate: (d) {
                  final w = MediaQuery.sizeOf(context).width;
                  setState(() {
                    _playerX = (_playerX + d.delta.dx / w).clamp(0.08, 0.92);
                  });
                },
                onPanUpdate: (d) {
                  final w = MediaQuery.sizeOf(context).width;
                  setState(() {
                    _playerX = (_playerX + d.delta.dx / w).clamp(0.08, 0.92);
                  });
                },
                child: MouseRegion(
                  onHover: (event) {
                    final w = MediaQuery.sizeOf(context).width;
                    if (w > 0) {
                      _playerX = (event.position.dx / w).clamp(0.08, 0.92);
                    }
                  },
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _GameArenaPainter(
                        playerX: _playerX,
                        playerY: _playerY,
                        deepakActive: _deepakActive,
                        invuln: _invulnTicks > 0 && (_invulnTicks % 6 < 3),
                        bullets: _bullets,
                        aliens: _aliens,
                        sparks: _sparks,
                      ),
                      size: Size.infinite,
                    ),
                  ),
                ),
              ),
            ),

            // Top Game HUD
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: SafeArea(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.cardSurface.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppTheme.cyan.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Text(
                            isMobile
                                ? 'LAP $_lap/3  •  $_score'
                                : '$lapLabel  •  SCORE $_score',
                            style: AppTheme.mono(
                              size: 11,
                              color: AppTheme.cyan,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Row(
                          children: List.generate(_maxHp, (i) {
                            final alive = i < _hp;
                            return Padding(
                              padding: const EdgeInsets.only(right: 4),
                              child: Icon(
                                Icons.favorite_rounded,
                                size: 18,
                                color: alive
                                    ? const Color(0xFFFF4D6D)
                                    : AppTheme.textMuted.withValues(alpha: 0.3),
                              ),
                            );
                          }),
                        ),
                        const Spacer(),
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: _confirmExit,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF4D6D)
                                    .withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFFFF4D6D)
                                      .withValues(alpha: 0.65),
                                ),
                              ),
                              child: Text(
                                'EXIT GAME',
                                style: AppTheme.mono(
                                  size: 11,
                                  color: const Color(0xFFFF4D6D),
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (boss != null) ...[
                      const SizedBox(height: 10),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                          children: [
                            Text(
                              'BOSS // ALIEN OVERLORD (${boss.hp}/${boss.maxHp})',
                              style: AppTheme.mono(
                                size: 10,
                                color: AppTheme.magenta,
                                weight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: (boss.hp / boss.maxHp).clamp(0.0, 1.0),
                                minHeight: 7,
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.1,
                                ),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppTheme.magenta,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Bottom Arcade Controls (Left, Right, Spread Burst, Shield Dash)
            if (!_victory)
              Positioned(
                bottom: 18,
                left: 16,
                right: 16,
                child: SafeArea(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          _ArcadeBtn(
                            icon: Icons.arrow_back_rounded,
                            color: AppTheme.cyan,
                            onTap: () => setState(
                              () => _playerX = (_playerX - 0.08).clamp(
                                0.08,
                                0.92,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          _ArcadeBtn(
                            icon: Icons.arrow_forward_rounded,
                            color: AppTheme.cyan,
                            onTap: () => setState(
                              () => _playerX = (_playerX + 0.08).clamp(
                                0.08,
                                0.92,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          _ArcadeTextBtn(
                            label: _dashCooldown > 0 ? 'SHIELD...' : 'SHIELD',
                            color: AppTheme.emerald,
                            enabled: _dashCooldown == 0,
                            onTap: _triggerDash,
                          ),
                          const SizedBox(width: 10),
                          _ArcadeTextBtn(
                            label: 'BURST FIRE',
                            color: AppTheme.magenta,
                            enabled: true,
                            onTap: _fireBurst,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

            // Ask for Help or Die choice when HP hits 0
            if (_awaitingHelpChoice && !_victory)
              Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.all(24),
                  decoration: AppTheme.glassCard(
                    borderColor: const Color(0xFFFF4D6D),
                    glowColor: const Color(0xFFFF4D6D),
                    opacity: 0.96,
                    borderRadius: 22,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'SUIT CRITICAL // HP ZERO',
                          style: AppTheme.mono(
                            size: 11,
                            color: const Color(0xFFFF4D6D),
                            weight: FontWeight.w700,
                            letterSpacing: 1.4,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'You Are Down!',
                          style: AppTheme.heading(size: isMobile ? 22 : 26),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'The Alien fleet overwhelmed you. Will you send a distress signal to Commander Deepak, or fall in deep space?',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.textSecondary,
                            height: 1.55,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Wrap(
                          spacing: 12,
                          runSpacing: 10,
                          alignment: WrapAlignment.center,
                          children: [
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.amber,
                                foregroundColor: AppTheme.voidBg,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 13,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: _callDeepakForHelp,
                              icon: const Icon(Icons.bolt_rounded, size: 18),
                              label: const Text(
                                'Ask Deepak for Help',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFFFF4D6D),
                                side: const BorderSide(
                                  color: Color(0xFFFF4D6D),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 13,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: widget.onAbandon,
                              child: const Text(
                                'Die Here',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // Commander Deepak Revive Banner
            if (_reviveBannerTicks > 0)
              Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.all(22),
                  decoration: AppTheme.glassCard(
                    borderColor: AppTheme.amber,
                    glowColor: AppTheme.amber,
                    opacity: 0.95,
                    borderRadius: 20,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'COMMANDER DEEPAK JOINS THE FIGHT!',
                        style: AppTheme.mono(
                          size: 12,
                          color: AppTheme.amber,
                          weight: FontWeight.w700,
                          letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '"Not on my watch! Let\'s save the world together!"',
                        textAlign: TextAlign.center,
                        style: AppTheme.heading(size: isMobile ? 18 : 22),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'REVIVED FULL HP  •  DEEPAK FIRING TWIN CANNONS',
                        style: AppTheme.mono(
                          size: 11,
                          color: AppTheme.emerald,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Victory Overlay
            if (_victory)
              Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.all(28),
                  decoration: AppTheme.glassCard(
                    borderColor: AppTheme.emerald,
                    glowColor: AppTheme.emerald,
                    opacity: 0.96,
                    borderRadius: 24,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.verified_rounded,
                        size: 46,
                        color: AppTheme.emerald,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _deepakRevived
                            ? 'YOU & DEEPAK SAVED THE WORLD!'
                            : 'YOU SAVED DEEPAK\'S ORBIT!',
                        textAlign: TextAlign.center,
                        style: AppTheme.heading(size: isMobile ? 21 : 27),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Score: $_score  •  Ready to reopen Deepak\'s Orbit',
                        textAlign: TextAlign.center,
                        style: AppTheme.mono(size: 12.5, color: AppTheme.cyan),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.emerald,
                          foregroundColor: AppTheme.voidBg,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: widget.onVictory,
                        icon: const Icon(Icons.public_rounded, size: 18),
                        label: const Text(
                          'Open Deepak\'s Orbit',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ArcadeBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ArcadeBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: AppTheme.cardSurface.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.55)),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
      ),
    );
  }
}

class _ArcadeTextBtn extends StatelessWidget {
  final String label;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;

  const _ArcadeTextBtn({
    required this.label,
    required this.color,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Opacity(
          opacity: enabled ? 1.0 : 0.45,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color.withValues(alpha: 0.65)),
            ),
            child: Text(
              label,
              style: AppTheme.mono(
                size: 11,
                color: color,
                weight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GameArenaPainter extends CustomPainter {
  final double playerX;
  final double playerY;
  final bool deepakActive;
  final bool invuln;
  final List<_Bullet> bullets;
  final List<_Alien> aliens;
  final List<_HitSpark> sparks;

  _GameArenaPainter({
    required this.playerX,
    required this.playerY,
    required this.deepakActive,
    required this.invuln,
    required this.bullets,
    required this.aliens,
    required this.sparks,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Bullets
    for (final b in bullets) {
      final pos = Offset(b.x * size.width, b.y * size.height);
      canvas.drawCircle(pos, b.radius, Paint()..color = b.color);
      canvas.drawCircle(
        pos,
        b.radius * 2.2,
        Paint()..color = b.color.withValues(alpha: 0.24),
      );
    }

    // Aliens (custom alien head, glowing eyes, antennae & tentacles)
    for (final a in aliens) {
      final pos = Offset(a.x * size.width, a.y * size.height);
      _drawAlien(canvas, pos, a);
    }

    // Hit sparks
    for (final s in sparks) {
      canvas.drawCircle(
        Offset(s.x * size.width, s.y * size.height),
        2.8,
        Paint()..color = s.color.withValues(alpha: s.life.clamp(0.0, 1.0)),
      );
    }

    // Player Astronaut holding plasma gun
    if (!invuln) {
      _drawArmedAstronaut(
        canvas,
        Offset(playerX * size.width, playerY * size.height),
        suitColor: const Color(0xFFF8FAFC),
        visorColor: AppTheme.cyan,
        gunColor: AppTheme.cyan,
        scale: 1.0,
      );
    } else {
      // Shield halo when dashing/invulnerable
      canvas.drawCircle(
        Offset(playerX * size.width, playerY * size.height),
        34,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..color = AppTheme.cyan.withValues(alpha: 0.6),
      );
    }

    // Commander Deepak: Bigger, stronger golden-cyan Astronaut with heavy cannon!
    if (deepakActive) {
      _drawArmedAstronaut(
        canvas,
        Offset(
          (playerX - 0.14).clamp(0.06, 0.86) * size.width,
          (playerY + 0.01) * size.height,
        ),
        suitColor: const Color(0xFFFEF3C7),
        visorColor: AppTheme.amber,
        gunColor: AppTheme.amber,
        scale: 1.32,
        hasCrownAura: true,
      );
    }
  }

  void _drawAlien(Canvas canvas, Offset pos, _Alien a) {
    final r = a.isBoss ? 36.0 : 17.0;

    // Aura
    canvas.drawCircle(
      pos,
      r * 1.45,
      Paint()..color = a.color.withValues(alpha: 0.18),
    );

    // Tentacles / lower claws
    final legPaint = Paint()
      ..color = a.color
      ..strokeWidth = a.isBoss ? 4.5 : 2.5
      ..strokeCap = StrokeCap.round;
    for (final dx in [-0.65, -0.25, 0.25, 0.65]) {
      canvas.drawLine(
        Offset(pos.dx + dx * r * 0.6, pos.dy + r * 0.3),
        Offset(pos.dx + dx * r, pos.dy + r * 0.95),
        legPaint,
      );
    }

    // Alien dome head
    canvas.drawOval(
      Rect.fromCenter(center: pos, width: r * 1.7, height: r * 1.35),
      Paint()..color = a.color,
    );

    // Glowing alien eyes
    final eyePaint = Paint()..color = AppTheme.voidBg;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(pos.dx - r * 0.34, pos.dy),
        width: r * 0.42,
        height: r * 0.28,
      ),
      eyePaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(pos.dx + r * 0.34, pos.dy),
        width: r * 0.42,
        height: r * 0.28,
      ),
      eyePaint,
    );
    canvas.drawCircle(
      Offset(pos.dx - r * 0.34, pos.dy),
      r * 0.09,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(pos.dx + r * 0.34, pos.dy),
      r * 0.09,
      Paint()..color = Colors.white,
    );
  }

  void _drawArmedAstronaut(
    Canvas canvas,
    Offset pos, {
    required Color suitColor,
    required Color visorColor,
    required Color gunColor,
    required double scale,
    bool hasCrownAura = false,
  }) {
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.scale(scale);

    if (hasCrownAura) {
      canvas.drawCircle(
        Offset.zero,
        30,
        Paint()..color = visorColor.withValues(alpha: 0.20),
      );
    }

    // Legs
    final limbPaint = Paint()
      ..color = suitColor
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(-6, 10), const Offset(-8, 24), limbPaint);
    canvas.drawLine(const Offset(6, 10), const Offset(8, 24), limbPaint);

    // Torso
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-11, -10, 22, 22),
        const Radius.circular(7),
      ),
      Paint()..color = suitColor,
    );

    // Helmet + Visor
    canvas.drawCircle(const Offset(0, -18), 11, Paint()..color = suitColor);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-7, -23, 14, 9),
        const Radius.circular(4),
      ),
      Paint()..color = visorColor,
    );

    // Plasma Gun held on right arm pointing up
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(9, -18, 6, 18),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF334155),
    );
    canvas.drawCircle(const Offset(12, -20), 3.5, Paint()..color = gunColor);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GameArenaPainter oldDelegate) => true;
}
