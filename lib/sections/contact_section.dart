import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/portfolio_data.dart';
import '../theme/app_theme.dart';
import '../utils/url_helper.dart';
import '../widgets/section_header.dart';
import '../widgets/tilt_3d_card.dart';

/// Deep-Space Comms & Interactive Terminal Contact Deck.
class ContactSection extends StatefulWidget {
  const ContactSection({super.key});

  @override
  State<ContactSection> createState() => _ContactSectionState();
}

class _ContactSectionState extends State<ContactSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  final TextEditingController _cmdController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _termScroll = ScrollController();

  final List<_TerminalLine> _lines = [
    const _TerminalLine(
      r'deepak@orbit:~$ whoami',
      isCommand: true,
    ),
    const _TerminalLine(
      'Deepak Rathod — Flutter, React Native, Next.js & Python AI Engineer (Mumbai, MH)',
    ),
    const _TerminalLine(
      'Type "help" or tap a command below to inspect telemetry.',
      color: AppTheme.textMuted,
    ),
  ];

  static const List<String> _quickCommands = [
    'help',
    'exp',
    'projects',
    'skills',
    'education',
    'hobbies',
    'hire',
    'ping',
    'clear',
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _cmdController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    _termScroll.dispose();
    super.dispose();
  }

  void _runCommand(String raw) {
    final cmd = raw.trim().toLowerCase();
    if (cmd.isEmpty) return;

    _cmdController.clear();

    if (cmd == 'clear') {
      setState(() => _lines.clear());
      return;
    }

    setState(() {
      _lines.add(_TerminalLine('deepak@orbit:~\$ $cmd', isCommand: true));
      switch (cmd) {
        case 'help':
          _lines.add(const _TerminalLine(
            'Commands: whoami | exp | projects | skills | education | hobbies | hire | ping | links | clear',
            color: AppTheme.cyan,
          ));
          break;
        case 'whoami':
          _lines.add(const _TerminalLine(
            'Deepak Rathod | Mumbai, Maharashtra | Building 60fps Flutter & AI apps.',
          ));
          break;
        case 'exp':
          _lines.add(const _TerminalLine(
            '1) Informatia AI Pvt. Ltd. (June 2026 - Present) — Software Developer (Flutter & AI)',
            color: AppTheme.magenta,
          ));
          _lines.add(const _TerminalLine(
            '2) Stew Digital Solutions Pvt. Ltd. (Nov 2025 - May 2026, 6 mos) — Flutter & Cross-Platform Dev',
            color: AppTheme.cyan,
          ));
          break;
        case 'projects':
          _lines.add(const _TerminalLine(
            '• IOne (Informatia One CRM) — Live on Google Play Store (Flutter)\n• DermX — Live Web Platform at derm-x.informatia.ai (Flutter Web + Python)',
            color: AppTheme.cyan,
          ));
          break;
        case 'skills':
          _lines.add(const _TerminalLine(
            'Flutter, Dart, React Native, JS, React, Next.js, Python, MySQL, MongoDB, Firebase, Supabase, Play Console & App Store',
            color: AppTheme.emerald,
          ));
          break;
        case 'education':
          _lines.add(const _TerminalLine(
            'Viva College, Virar — Bachelor of Science in Information Technology (B.Sc. IT)',
            color: AppTheme.amber,
          ));
          break;
        case 'hobbies':
          _lines.add(const _TerminalLine(
            'Off-duty orbits: Coding | Gaming | Workout | Bike Riding',
            color: AppTheme.emerald,
          ));
          break;
        case 'ping':
          _lines.add(const _TerminalLine(
            'PING mumbai.orbit.deepak: 12ms • UPLINK 100% • READY FOR TRANSMISSION',
            color: AppTheme.emerald,
          ));
          break;
        case 'hire':
          _lines.add(const _TerminalLine(
            'Open for high-impact Flutter, Cross-Platform & AI roles! Email: ${PortfolioData.email}',
            color: AppTheme.amber,
          ));
          break;
        case 'links':
        case 'contact':
          _lines.add(const _TerminalLine(
            'Email: ${PortfolioData.email}\nGitHub: ${PortfolioData.githubUrl}\nLinkedIn: ${PortfolioData.linkedinUrl}',
            color: AppTheme.cyan,
          ));
          break;
        default:
          _lines.add(_TerminalLine(
            'Command not found: "$cmd". Try "help".',
            color: AppTheme.magenta,
          ));
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_termScroll.hasClients) {
        _termScroll.animateTo(
          _termScroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _transmitEmail(BuildContext context) {
    final subject = _subjectController.text.trim().isEmpty
        ? 'Mission Collaboration — Portfolio Inquiry'
        : _subjectController.text.trim();
    final body = _messageController.text.trim();
    final uri = Uri(
      scheme: 'mailto',
      path: PortfolioData.email,
      queryParameters: {
        'subject': subject,
        if (body.isNotEmpty) 'body': body,
      },
    );
    openExternalUrl(context, uri.toString());
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobile(context);
    final width = AppTheme.contentWidth(context);

    return Padding(
      padding: EdgeInsets.only(
        top: isMobile ? 36 : 52,
        bottom: 44,
      ),
      child: Center(
        child: SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                tag: '06 // Deep-Space Comms',
                title: 'Establish Uplink & Collaborate',
                subtitle:
                    'Run commands in the orbit terminal or compose a direct transmission to launch something extraordinary.',
                accentColor: AppTheme.amber,
              ),
              const SizedBox(height: 22),
              IntrinsicHeight(
                child: Flex(
                  direction: isMobile ? Axis.vertical : Axis.horizontal,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                  // Left: Interactive Space Comms Terminal
                  Expanded(
                    flex: isMobile ? 0 : 6,
                    child: Container(
                      decoration: AppTheme.glassCard(
                        borderColor: AppTheme.cyan.withValues(alpha: 0.45),
                        glowColor: AppTheme.cyan,
                        opacity: 0.85,
                        borderRadius: 22,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.04),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(22),
                              ),
                              border: const Border(
                                bottom: BorderSide(color: AppTheme.cardBorder),
                              ),
                            ),
                            child: Row(
                              children: [
                                _dot(const Color(0xFFFF5F56)),
                                const SizedBox(width: 7),
                                _dot(const Color(0xFFFFBD2E)),
                                const SizedBox(width: 7),
                                _dot(const Color(0xFF27C93F)),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    'deepak@orbit — bash',
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.mono(
                                      size: 12,
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.emerald
                                        .withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    'LIVE',
                                    style: AppTheme.mono(
                                      size: 9.5,
                                      color: AppTheme.emerald,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 235,
                            child: ListView.builder(
                              controller: _termScroll,
                              padding: const EdgeInsets.all(16),
                              itemCount: _lines.length,
                              itemBuilder: (context, i) {
                                final line = _lines[i];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 7),
                                  child: SelectableText(
                                    line.text,
                                    style: AppTheme.mono(
                                      size: 12.5,
                                      color: line.isCommand
                                          ? AppTheme.emerald
                                          : (line.color ??
                                              AppTheme.textPrimary),
                                      weight: line.isCommand
                                          ? FontWeight.w700
                                          : FontWeight.w400,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Wrap(
                              spacing: 7,
                              runSpacing: 7,
                              children: _quickCommands.map((cmd) {
                                return MouseRegion(
                                  cursor: SystemMouseCursors.click,
                                  child: GestureDetector(
                                    onTap: () => _runCommand(cmd),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTheme.cyan
                                            .withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: AppTheme.cyan
                                              .withValues(alpha: 0.35),
                                        ),
                                      ),
                                      child: Text(
                                        cmd,
                                        style: AppTheme.mono(
                                          size: 11.5,
                                          color: AppTheme.cyan,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Text(
                                  '\$ ',
                                  style: AppTheme.mono(
                                    size: 14,
                                    color: AppTheme.emerald,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                                Expanded(
                                  child: TextField(
                                    controller: _cmdController,
                                    onSubmitted: _runCommand,
                                    style: AppTheme.mono(
                                      size: 13.5,
                                      color: AppTheme.textPrimary,
                                    ),
                                    decoration: InputDecoration(
                                      isDense: true,
                                      border: InputBorder.none,
                                      hintText: 'Type a command (e.g. projects)...',
                                      hintStyle: AppTheme.mono(
                                        size: 13,
                                        color: AppTheme.textMuted,
                                      ),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () =>
                                      _runCommand(_cmdController.text),
                                  icon: const Icon(
                                    Icons.send_rounded,
                                    size: 18,
                                    color: AppTheme.cyan,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: isMobile ? 0 : 24, height: isMobile ? 24 : 0),

                  // Right: Signal Beacon + Quick-Compose Dispatch + Social Orbits
                  Expanded(
                    flex: isMobile ? 0 : 5,
                    child: Tilt3DCard(
                      glowColor: AppTheme.amber,
                      maxTilt: 0.08,
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Animated Deep-Space Signal Beacon Header
                          Row(
                            children: [
                              SizedBox(
                                width: 42,
                                height: 42,
                                child: AnimatedBuilder(
                                  animation: _pulseController,
                                  builder: (context, _) {
                                    return CustomPaint(
                                      painter: _SignalBeaconPainter(
                                        progress: _pulseController.value,
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'UPLINK READY  •  MUMBAI, MH',
                                      style: AppTheme.mono(
                                        size: 10.5,
                                        color: AppTheme.amber,
                                        weight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      'Dispatch Mission Brief',
                                      style: AppTheme.heading(size: 20),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Quick-Compose Subject & Message
                          _CommsInput(
                            controller: _subjectController,
                            hint: 'Subject (e.g. Flutter App / Role)',
                            maxLines: 1,
                          ),
                          const SizedBox(height: 10),
                          _CommsInput(
                            controller: _messageController,
                            hint: 'Write your message for Deepak...',
                            maxLines: 3,
                          ),
                          const SizedBox(height: 14),

                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.amber,
                                foregroundColor: AppTheme.voidBg,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(13),
                                ),
                              ),
                              onPressed: () => _transmitEmail(context),
                              icon: const Icon(
                                Icons.rocket_launch_rounded,
                                size: 18,
                              ),
                              label: const Text(
                                'Transmit via Email',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14.5,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Copyable Email Strip
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.voidBg.withValues(alpha: 0.72),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppTheme.cardBorder),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.email_rounded,
                                  size: 16,
                                  color: AppTheme.cyan,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: SelectableText(
                                    PortfolioData.email,
                                    style: AppTheme.mono(
                                      size: 11.5,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  tooltip: 'Copy email',
                                  onPressed: () => copyToClipboard(
                                    context,
                                    PortfolioData.email,
                                    message: 'Email copied to clipboard!',
                                  ),
                                  icon: const Icon(
                                    Icons.copy_rounded,
                                    size: 16,
                                    color: AppTheme.cyan,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),

                          Wrap(
                            spacing: 9,
                            runSpacing: 9,
                            children: [
                              _SocialChip(
                                label: 'GitHub',
                                icon: Icons.code_rounded,
                                color: AppTheme.textPrimary,
                                onTap: () => openExternalUrl(
                                    context, PortfolioData.githubUrl),
                              ),
                              _SocialChip(
                                label: 'LinkedIn',
                                icon: Icons.work_rounded,
                                color: AppTheme.cyan,
                                onTap: () => openExternalUrl(
                                    context, PortfolioData.linkedinUrl),
                              ),
                              _SocialChip(
                                label: 'Resume',
                                icon: Icons.description_rounded,
                                color: AppTheme.emerald,
                                onTap: () => openExternalUrl(
                                    context, PortfolioData.resumeUrl),
                              ),
                              _SocialChip(
                                label: 'Instagram',
                                icon: Icons.camera_alt_rounded,
                                color: AppTheme.magenta,
                                onTap: () => openExternalUrl(
                                    context, PortfolioData.instagramUrl),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                ),
              ),
              const SizedBox(height: 36),
              const Divider(color: AppTheme.cardBorder, height: 1),
              const SizedBox(height: 18),
              Center(
                child: Text(
                  'Built in pure Flutter Web by Deepak Rathod  •  Mumbai, Maharashtra',
                  textAlign: TextAlign.center,
                  style: AppTheme.mono(
                    size: 12,
                    color: AppTheme.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dot(Color color) {
    return Container(
      width: 11,
      height: 11,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _CommsInput extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;

  const _CommsInput({
    required this.controller,
    required this.hint,
    required this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(
        fontSize: 13.5,
        color: AppTheme.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontSize: 13,
          color: AppTheme.textMuted,
        ),
        filled: true,
        fillColor: AppTheme.voidBg.withValues(alpha: 0.72),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 11,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.amber, width: 1.3),
        ),
      ),
    );
  }
}

class _SignalBeaconPainter extends CustomPainter {
  final double progress;

  _SignalBeaconPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = math.min(size.width, size.height) * 0.48;

    for (final offset in [0.0, 0.5]) {
      final p = (progress + offset) % 1.0;
      canvas.drawCircle(
        center,
        4 + p * maxR,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = AppTheme.amber.withValues(alpha: (1.0 - p) * 0.75),
      );
    }
    canvas.drawCircle(center, 5.5, Paint()..color = AppTheme.amber);
  }

  @override
  bool shouldRepaint(covariant _SignalBeaconPainter oldDelegate) => true;
}

class _TerminalLine {
  final String text;
  final bool isCommand;
  final Color? color;

  const _TerminalLine(
    this.text, {
    this.isCommand = false,
    this.color,
  });
}

class _SocialChip extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _SocialChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  State<_SocialChip> createState() => _SocialChipState();
}

class _SocialChipState extends State<_SocialChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          decoration: BoxDecoration(
            color: _hovered
                ? widget.color.withValues(alpha: 0.16)
                : AppTheme.voidBg.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: _hovered ? widget.color : AppTheme.cardBorder,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, size: 15, color: widget.color),
              const SizedBox(width: 7),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: widget.color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
