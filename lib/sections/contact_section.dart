import 'dart:convert';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

import '../data/portfolio_data.dart';
import '../theme/app_theme.dart';
import '../utils/url_helper.dart';
import '../utils/web_file_picker.dart';
import '../widgets/responsive_chip_list.dart';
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
  final TextEditingController _senderEmailController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _termScroll = ScrollController();

  final List<PickedAttachment> _attachments = [];
  bool _isSending = false;
  String? _statusMessage;
  bool _statusIsError = false;
  int _templateIndex = 0;

  static const List<Map<String, String>> _autoTemplates = [
    {
      'subject': 'Flutter App Development Inquiry',
      'body': 'Hi Deepak,\n\nI checked out your 3D Flutter portfolio and I\'d love to discuss building a high-FPS mobile/web app together. Let me know your availability for a quick call!\n\nBest regards,',
    },
    {
      'subject': 'Full-Time / Contract Flutter & AI Opportunity',
      'body': 'Hi Deepak,\n\nYour experience with Flutter, React Native, Next.js, and Python AI at Informatia AI & Stew Digital really stood out. We have an exciting role that fits your stack—are you open to chatting this week?\n\nThanks,',
    },
    {
      'subject': 'AI + Cross-Platform Product Collaboration',
      'body': 'Hey Deepak,\n\nLoved your work on IOne and DermX! We\'re exploring an AI-powered product and would love your help architecting the Flutter frontend and Python integration.\n\nCheers,',
    },
    {
      'subject': 'Quick Hello & Networking',
      'body': 'Hi Deepak,\n\nJust wanted to connect—awesome 3D space portfolio! Would be great to stay in touch for future Flutter and web collaborations.\n\nBest,',
    },
  ];

  final List<_TerminalLine> _lines = [
    const _TerminalLine(r'deepak@orbit:~$ whoami', isCommand: true),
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
    _senderEmailController.dispose();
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
          _lines.add(
            const _TerminalLine(
              'Commands: whoami | exp | projects | skills | education | hobbies | hire | ping | links | clear',
              color: AppTheme.cyan,
            ),
          );
          break;
        case 'whoami':
          _lines.add(
            const _TerminalLine(
              'Deepak Rathod | Mumbai, Maharashtra | Building 60fps Flutter & AI apps.',
            ),
          );
          break;
        case 'exp':
          _lines.add(
            const _TerminalLine(
              '1) Informatia AI Pvt. Ltd. (June 2026 - Present) — Software Developer (Flutter & AI)',
              color: AppTheme.magenta,
            ),
          );
          _lines.add(
            const _TerminalLine(
              '2) Stew Digital Solutions Pvt. Ltd. (Nov 2025 - May 2026, 6 mos) — Flutter & Cross-Platform Dev',
              color: AppTheme.cyan,
            ),
          );
          break;
        case 'projects':
          _lines.add(
            const _TerminalLine(
              '• IOne (Informatia One CRM) — Live on Google Play Store (Flutter)\n• DermX — Live Web Platform at derm-x.informatia.ai (Flutter Web + Python)',
              color: AppTheme.cyan,
            ),
          );
          break;
        case 'skills':
          _lines.add(
            const _TerminalLine(
              'Flutter, Dart, React Native, JS, React, Next.js, Python, MySQL, MongoDB, Firebase, Supabase, Play Console & App Store',
              color: AppTheme.emerald,
            ),
          );
          break;
        case 'education':
          _lines.add(
            const _TerminalLine(
              'Viva College, Virar — Bachelor of Science in Information Technology (B.Sc. IT)',
              color: AppTheme.amber,
            ),
          );
          break;
        case 'hobbies':
          _lines.add(
            const _TerminalLine(
              'Off-duty orbits: Coding | Gaming | Workout | Bike Riding',
              color: AppTheme.emerald,
            ),
          );
          break;
        case 'ping':
          _lines.add(
            const _TerminalLine(
              'PING mumbai.orbit.deepak: 12ms • UPLINK 100% • READY FOR TRANSMISSION',
              color: AppTheme.emerald,
            ),
          );
          break;
        case 'hire':
          _lines.add(
            const _TerminalLine(
              'Open for high-impact Flutter, Cross-Platform & AI roles! Email: ${PortfolioData.email}',
              color: AppTheme.amber,
            ),
          );
          break;
        case 'links':
        case 'contact':
          _lines.add(
            const _TerminalLine(
              'Email: ${PortfolioData.email}\nGitHub: ${PortfolioData.githubUrl}\nLinkedIn: ${PortfolioData.linkedinUrl}',
              color: AppTheme.cyan,
            ),
          );
          break;
        default:
          _lines.add(
            _TerminalLine(
              'Command not found: "$cmd". Try "help".',
              color: AppTheme.magenta,
            ),
          );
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

  void _autoGenerateMail() {
    final tpl = _autoTemplates[_templateIndex % _autoTemplates.length];
    _templateIndex++;
    setState(() {
      _subjectController.text = tpl['subject']!;
      _messageController.text = tpl['body']!;
      _statusMessage = null;
    });
  }

  Future<void> _pickFiles() async {
    final picked = await pickWebAttachments();
    if (picked.isEmpty || !mounted) return;
    setState(() {
      _attachments.addAll(picked);
      _statusMessage = null;
    });
  }

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  Future<void> _transmitDirectEmail() async {
    final senderEmail = _senderEmailController.text.trim();
    final subject = _subjectController.text.trim().isEmpty
        ? 'Portfolio Transmission'
        : _subjectController.text.trim();
    final message = _messageController.text.trim();

    if (!_emailRegex.hasMatch(senderEmail)) {
      setState(() {
        _statusIsError = true;
        _statusMessage = 'ERR // INVALID COMMS FREQUENCY — Enter a valid email (e.g. alex@domain.com).';
      });
      return;
    }
    if (message.isEmpty) {
      setState(() {
        _statusIsError = true;
        _statusMessage =
            'ERR // EMPTY PAYLOAD — Write a transmission or tap Auto-Generate.';
      });
      return;
    }

    final totalBytes = _attachments.fold<int>(
      0,
      (sum, att) => sum + att.bytes.length,
    );
    if (totalBytes > 5 * 1024 * 1024) {
      setState(() {
        _statusIsError = true;
        _statusMessage =
            'ERR // PAYLOAD TOO HEAVY — Keep total attachments under 5 MB.';
      });
      return;
    }

    setState(() {
      _isSending = true;
      _statusMessage = null;
    });

    try {
      final useWeb3Forms = PortfolioData.web3FormsAccessKey.isNotEmpty;
      final endpoint = useWeb3Forms
          ? 'https://api.web3forms.com/submit'
          : 'https://formsubmit.co/ajax/${PortfolioData.email}';
      final uri = Uri.parse(endpoint);

      late final int statusCode;

      if (_attachments.isEmpty) {
        final payload = useWeb3Forms
            ? {
                'access_key': PortfolioData.web3FormsAccessKey,
                'email': senderEmail,
                'replyto': senderEmail,
                'subject': subject,
                'message': message,
              }
            : {
                'email': senderEmail,
                '_replyto': senderEmail,
                '_subject': subject,
                'message': message,
                '_captcha': 'false',
              };

        final resp = await http
            .post(
              uri,
              headers: const {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
              },
              body: jsonEncode(payload),
            )
            .timeout(const Duration(seconds: 12));
        statusCode = resp.statusCode;
      } else {
        final req = http.MultipartRequest('POST', uri)
          ..headers['Accept'] = 'application/json'
          ..fields['email'] = senderEmail
          ..fields[useWeb3Forms ? 'replyto' : '_replyto'] = senderEmail
          ..fields[useWeb3Forms ? 'subject' : '_subject'] = subject
          ..fields['message'] = message;

        if (useWeb3Forms) {
          req.fields['access_key'] = PortfolioData.web3FormsAccessKey;
        } else {
          req.fields['_captcha'] = 'false';
        }

        for (final att in _attachments) {
          req.files.add(
            http.MultipartFile.fromBytes(
              'attachment',
              att.bytes,
              filename: att.name,
            ),
          );
        }

        final streamed = await req.send().timeout(const Duration(seconds: 20));
        statusCode = streamed.statusCode;
      }

      if (!mounted) return;

      if (statusCode >= 200 && statusCode < 300) {
        setState(() {
          _isSending = false;
          _statusIsError = false;
          _statusMessage =
              'UPLINK CONFIRMED // Delivered to Deepak (${_attachments.length} attachment${_attachments.length == 1 ? '' : 's'}).';
          _messageController.clear();
          _subjectController.clear();
          _attachments.clear();
        });
      } else {
        setState(() {
          _isSending = false;
          _statusIsError = true;
          _statusMessage =
              'ERR // RELAY CODE $statusCode — Retry or copy Deepak\'s frequency below.';
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _statusIsError = true;
        _statusMessage = 'ERR // SIGNAL BLOCKED — Copy Deepak\'s email frequency below to transmit.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobile(context);
    final width = AppTheme.contentWidth(context);

    return Padding(
      padding: EdgeInsets.only(top: isMobile ? 36 : 52, bottom: 44),
      child: Center(
        child: SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                tag: '06 // Deep-Space Comms',
                title: 'Establish Uplink & Collaborate',
                subtitle: 'Run commands in the orbit terminal or compose a direct transmission to launch something extraordinary.',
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
                                  bottom: BorderSide(
                                    color: AppTheme.cardBorder,
                                  ),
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
                                      color: AppTheme.emerald.withValues(
                                        alpha: 0.16,
                                      ),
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
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: ResponsiveChipList(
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
                                          color: AppTheme.cyan.withValues(
                                            alpha: 0.1,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: AppTheme.cyan.withValues(
                                              alpha: 0.35,
                                            ),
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
                                        hintText:
                                            'Type a command (e.g. projects)...',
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
                    SizedBox(
                      width: isMobile ? 0 : 24,
                      height: isMobile ? 24 : 0,
                    ),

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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                            const SizedBox(height: 14),

                            // Sender Email, Subject, Message + Auto-Generate + File Attachments
                            _CommsInput(
                              controller: _senderEmailController,
                              hint: 'Your Email (e.g. alex@company.com)',
                              maxLines: 1,
                              keyboardType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 9),
                            _CommsInput(
                              controller: _subjectController,
                              hint: 'Subject (e.g. Flutter App / Role)',
                              maxLines: 1,
                            ),
                            const SizedBox(height: 9),
                            _CommsInput(
                              controller: _messageController,
                              hint: 'Write your message for Deepak...',
                              maxLines: 3,
                            ),
                            const SizedBox(height: 10),

                            // Auto-Generate Mail + Attach Files/Photos Row
                            ResponsiveChipList(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _ActionToolPill(
                                  label: 'Auto-Generate Mail',
                                  icon: Icons.auto_awesome_rounded,
                                  color: AppTheme.magenta,
                                  onTap: _autoGenerateMail,
                                ),
                                _ActionToolPill(
                                  label: 'Attach Files / Photos',
                                  icon: Icons.attach_file_rounded,
                                  color: AppTheme.cyan,
                                  onTap: _pickFiles,
                                ),
                              ],
                            ),

                            if (_attachments.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: List.generate(_attachments.length, (
                                  i,
                                ) {
                                  final att = _attachments[i];
                                  final kb = (att.sizeBytes / 1024).ceil();
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.cyan.withValues(
                                        alpha: 0.12,
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: AppTheme.cyan.withValues(
                                          alpha: 0.4,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.insert_drive_file_rounded,
                                          size: 13,
                                          color: AppTheme.cyan,
                                        ),
                                        const SizedBox(width: 5),
                                        ConstrainedBox(
                                          constraints: const BoxConstraints(
                                            maxWidth: 140,
                                          ),
                                          child: Text(
                                            '${att.name} (${kb}KB)',
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTheme.mono(
                                              size: 10.5,
                                              color: AppTheme.textPrimary,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        GestureDetector(
                                          onTap: () => setState(
                                            () => _attachments.removeAt(i),
                                          ),
                                          child: const Icon(
                                            Icons.close_rounded,
                                            size: 14,
                                            color: AppTheme.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                              ),
                            ],

                            if (_statusMessage != null) ...[
                              const SizedBox(height: 10),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      (_statusIsError
                                              ? AppTheme.magenta
                                              : AppTheme.emerald)
                                          .withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color:
                                        (_statusIsError
                                                ? AppTheme.magenta
                                                : AppTheme.emerald)
                                            .withValues(alpha: 0.55),
                                  ),
                                ),
                                child: Text(
                                  _statusMessage!,
                                  style: AppTheme.mono(
                                    size: 11.5,
                                    color: _statusIsError
                                        ? AppTheme.magenta
                                        : AppTheme.emerald,
                                  ),
                                ),
                              ),
                            ],

                            const SizedBox(height: 12),

                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.amber,
                                  foregroundColor: AppTheme.voidBg,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                ),
                                onPressed: _isSending
                                    ? null
                                    : _transmitDirectEmail,
                                icon: _isSending
                                    ? const SizedBox(
                                        width: 17,
                                        height: 17,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppTheme.voidBg,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.rocket_launch_rounded,
                                        size: 18,
                                      ),
                                label: Text(
                                  _isSending
                                      ? 'Transmitting...'
                                      : 'Send Directly to Mail',
                                  style: const TextStyle(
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
                                    context,
                                    PortfolioData.githubUrl,
                                  ),
                                ),
                                _SocialChip(
                                  label: 'LinkedIn',
                                  icon: Icons.work_rounded,
                                  color: AppTheme.cyan,
                                  onTap: () => openExternalUrl(
                                    context,
                                    PortfolioData.linkedinUrl,
                                  ),
                                ),
                                _SocialChip(
                                  label: 'Resume',
                                  icon: Icons.description_rounded,
                                  color: AppTheme.emerald,
                                  onTap: () => openExternalUrl(
                                    context,
                                    PortfolioData.resumeUrl,
                                  ),
                                ),
                                _SocialChip(
                                  label: 'Instagram',
                                  icon: Icons.camera_alt_rounded,
                                  color: AppTheme.magenta,
                                  onTap: () => openExternalUrl(
                                    context,
                                    PortfolioData.instagramUrl,
                                  ),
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
                  style: AppTheme.mono(size: 12, color: AppTheme.textMuted),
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
  final TextInputType? keyboardType;

  const _CommsInput({
    required this.controller,
    required this.hint,
    required this.maxLines,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 13.5, color: AppTheme.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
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

class _ActionToolPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionToolPill({
    required this.label,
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
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withValues(alpha: 0.45)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTheme.mono(
                  size: 11,
                  color: color,
                  weight: FontWeight.w700,
                ),
              ),
            ],
          ),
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

  const _TerminalLine(this.text, {this.isCommand = false, this.color});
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
