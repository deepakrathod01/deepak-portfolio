import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum SkillCategory { all, mobile, web, backendAi, tools }

class SkillNode {
  final String name;
  final String shortLabel;
  final SkillCategory category;
  final double proficiency; // 0.0 - 1.0
  final Color color;
  final String summary;

  const SkillNode({
    required this.name,
    required this.shortLabel,
    required this.category,
    required this.proficiency,
    required this.color,
    required this.summary,
  });
}

class JourneyMilestone {
  final String stepNumber;
  final String period;
  final String title;
  final String organization;
  final String location;
  final String badge;
  final Color accentColor;
  final String summary;
  final List<String> highlights;
  final List<String> stack;
  final bool isCurrent;

  const JourneyMilestone({
    required this.stepNumber,
    required this.period,
    required this.title,
    required this.organization,
    required this.location,
    required this.badge,
    required this.accentColor,
    required this.summary,
    required this.highlights,
    required this.stack,
    this.isCurrent = false,
  });
}

class PortfolioProject {
  final String id;
  final String title;
  final String tagline;
  final String category;
  final Color accentColor;
  final IconData icon;
  final String description;
  final String architectureNote;
  final List<String> features;
  final List<String> stack;
  final String repoUrl;
  final String? liveUrl;

  const PortfolioProject({
    required this.id,
    required this.title,
    required this.tagline,
    required this.category,
    required this.accentColor,
    required this.icon,
    required this.description,
    required this.architectureNote,
    required this.features,
    required this.stack,
    required this.repoUrl,
    this.liveUrl,
  });
}

class AchievementItem {
  final String title;
  final String subtitle;
  final String detail;
  final IconData icon;
  final Color color;

  const AchievementItem({
    required this.title,
    required this.subtitle,
    required this.detail,
    required this.icon,
    required this.color,
  });
}

class HobbyItem {
  final String title;
  final String tagline;
  final IconData icon;
  final Color color;

  const HobbyItem({
    required this.title,
    required this.tagline,
    required this.icon,
    required this.color,
  });
}

/// Central repository of Deepak Rathod's portfolio data.
/// Edit any field here to update the entire 3D website immediately.
class PortfolioData {
  PortfolioData._();

  static const String fullName = 'Deepak Rathod';
  static const String firstName = 'Deepak';
  static const String handle = 'deepakrathod01';
  static const String location = 'Mumbai, Maharashtra';
  static const String email = 'deepakrathod703083@gmail.com';

  static const String githubUrl = 'https://github.com/deepakrathod01';
  static const String linkedinUrl =
      'https://www.linkedin.com/in/deepak-rathod-4a86772b6/';
  static const String resumeUrl =
      'https://drive.google.com/file/d/1kRgkWhtR7aAsmmUwuMVHizhi8qc_3zly/view?usp=drive_link';
  static const String instagramUrl = 'https://www.instagram.com/dpak.jpg/';

  static const List<String> heroRoles = [
    'Flutter & Cross-Platform App Architect',
    'Production Mobile & Web Engineer',
    'React Native, Next.js & Python Dev',
    'AI-Powered App Builder',
  ];

  static const String bio =
      'App-first software engineer from Mumbai crafting fluid 60fps mobile & web products. '
      'Specialized in Flutter, Dart, React Native, Next.js, and Python AI backends — '
      'shipping production apps like IOne on Google Play and DermX at Informatia AI.';

  static const List<Map<String, String>> heroStats = [
    {'value': 'Play Store', 'label': 'IOne Live App'},
    {'value': '60fps', 'label': 'Flutter & 3D UI'},
    {'value': '16+', 'label': 'Techs & Databases'},
    {'value': 'B.Sc IT', 'label': 'Viva College'},
  ];

  static const List<SkillNode> skills = [
    SkillNode(
      name: 'Flutter',
      shortLabel: 'Flutter',
      category: SkillCategory.mobile,
      proficiency: 0.96,
      color: AppTheme.cyan,
      summary:
          'Primary weapon of choice: custom Canvas 3D engines, smooth 60fps animations, responsive web & mobile apps.',
    ),
    SkillNode(
      name: 'Dart',
      shortLabel: 'Dart',
      category: SkillCategory.mobile,
      proficiency: 0.95,
      color: Color(0xFF00B4AB),
      summary:
          'Null-safe async architecture, isolates, clean domain modeling, and high-performance UI state pipelines.',
    ),
    SkillNode(
      name: 'React Native',
      shortLabel: 'RN',
      category: SkillCategory.mobile,
      proficiency: 0.86,
      color: AppTheme.indigo,
      summary:
          'Cross-platform iOS/Android builds with native bridge modules, navigation flows, and smooth gesture animations.',
    ),
    SkillNode(
      name: 'Next.js',
      shortLabel: 'Next.js',
      category: SkillCategory.web,
      proficiency: 0.88,
      color: Color(0xFFE2E8F0),
      summary:
          'SSR/SSG web applications, App Router, API routes, SEO optimization, and rapid full-stack delivery.',
    ),
    SkillNode(
      name: 'React',
      shortLabel: 'React',
      category: SkillCategory.web,
      proficiency: 0.90,
      color: Color(0xFF61DAFB),
      summary:
          'Component-driven architecture, hooks, state orchestration, and interactive dashboards.',
    ),
    SkillNode(
      name: 'JavaScript',
      shortLabel: 'JS / TS',
      category: SkillCategory.web,
      proficiency: 0.90,
      color: AppTheme.amber,
      summary:
          'Modern ES6+, async/await patterns, DOM mastery, and full-stack JS/TS tooling.',
    ),
    SkillNode(
      name: 'Python',
      shortLabel: 'Python',
      category: SkillCategory.backendAi,
      proficiency: 0.85,
      color: Color(0xFF4ADE80),
      summary:
          'FastAPI/Flask microservices, automation scripts, data pipelines, and LLM/AI backend integrations.',
    ),
    SkillNode(
      name: 'Riverpod & Bloc',
      shortLabel: 'State',
      category: SkillCategory.mobile,
      proficiency: 0.92,
      color: AppTheme.magenta,
      summary:
          'Predictable reactive state management for scalable multi-module Flutter applications.',
    ),
    SkillNode(
      name: 'Firebase & Supabase',
      shortLabel: 'BaaS',
      category: SkillCategory.backendAi,
      proficiency: 0.88,
      color: Color(0xFFFB923C),
      summary:
          'Auth, real-time Firestore/Postgres, cloud functions, push notifications, and storage.',
    ),
    SkillNode(
      name: 'AI / LLM APIs',
      shortLabel: 'AI / LLM',
      category: SkillCategory.backendAi,
      proficiency: 0.86,
      color: Color(0xFFC084FC),
      summary:
          'Streaming AI chat UX, prompt pipelines, vector search integration, and intelligent automation.',
    ),
    SkillNode(
      name: 'REST & GraphQL',
      shortLabel: 'APIs',
      category: SkillCategory.backendAi,
      proficiency: 0.90,
      color: AppTheme.emerald,
      summary:
          'Clean repository layers, caching, pagination, WebSockets, and resilient offline-first sync.',
    ),
    SkillNode(
      name: 'Git, CI/CD & Figma',
      shortLabel: 'DevOps',
      category: SkillCategory.tools,
      proficiency: 0.88,
      color: Color(0xFFF43F5E),
      summary:
          'GitHub Actions workflows, pixel-accurate Figma-to-Flutter translation, and automated releases.',
    ),
    SkillNode(
      name: 'MySQL',
      shortLabel: 'MySQL',
      category: SkillCategory.backendAi,
      proficiency: 0.88,
      color: Color(0xFF38BDF8),
      summary:
          'Relational schema design, joins, indexing, stored queries, and production backend data modeling.',
    ),
    SkillNode(
      name: 'MongoDB',
      shortLabel: 'MongoDB',
      category: SkillCategory.backendAi,
      proficiency: 0.86,
      color: Color(0xFF22C55E),
      summary:
          'NoSQL document modeling, aggregation pipelines, Atlas cloud clusters, and flexible app schemas.',
    ),
    SkillNode(
      name: 'Play Console & App Store',
      shortLabel: 'App Stores',
      category: SkillCategory.tools,
      proficiency: 0.92,
      color: AppTheme.emerald,
      summary:
          'End-to-end Android & iOS release pipelines: signing, internal/closed testing, store listings, and production rollouts.',
    ),
    SkillNode(
      name: 'Web Apps & PWAs',
      shortLabel: 'Web Apps',
      category: SkillCategory.web,
      proficiency: 0.91,
      color: AppTheme.cyan,
      summary:
          'Responsive Flutter Web, React & Next.js web applications deployed with fast load times and SEO.',
    ),
  ];

  static const List<JourneyMilestone> journey = [
    JourneyMilestone(
      stepNumber: '01',
      period: 'Graduation Foundation',
      title: 'B.Sc. Information Technology (B.Sc. IT)',
      organization: 'Viva College, Virar',
      location: 'Virar, Maharashtra',
      badge: 'EDUCATION',
      accentColor: AppTheme.emerald,
      summary:
          'Built a rock-solid foundation in computer science, data structures, networking, database systems, and software engineering.',
      highlights: [
        'Mastered core programming logic, OOP principles, DBMS, and web technologies.',
        'Transitioned academic concepts into real-world mobile and web applications.',
        'Explored cross-platform development with Flutter & Dart alongside JavaScript.',
      ],
      stack: ['Computer Science', 'DBMS', 'JavaScript', 'Python', 'Flutter'],
    ),
    JourneyMilestone(
      stepNumber: '02',
      period: 'Nov 2025 – May 2026 (6 Months)',
      title: 'Flutter & Cross-Platform Developer',
      organization: 'Stew Digital Solutions Pvt. Ltd.',
      location: 'Navi Mumbai, Maharashtra',
      badge: 'INDUSTRY LAUNCH',
      accentColor: AppTheme.cyan,
      summary:
          'Shipped production mobile and web experiences in a fast-paced agency environment, owning end-to-end UI architecture and API integrations.',
      highlights: [
        'Engineered responsive Flutter & React Native screens with fluid 60fps transitions.',
        'Integrated RESTful APIs, authentication flows, and clean state management.',
        'Collaborated with designers & backend teams to deliver client-ready builds on schedule.',
      ],
      stack: ['Flutter', 'Dart', 'React Native', 'REST APIs', 'Firebase', 'Git'],
    ),
    JourneyMilestone(
      stepNumber: '03',
      period: 'June 2026 – Present',
      title: 'Software Developer (Flutter & AI)',
      organization: 'Informatia AI Pvt. Ltd.',
      location: 'Mumbai, Maharashtra',
      badge: 'CURRENT ORBIT',
      accentColor: AppTheme.magenta,
      isCurrent: true,
      summary:
          'Building next-generation AI-powered applications and intelligent user interfaces combining Flutter, modern web stacks, and Python AI backends.',
      highlights: [
        'Developing sleek, real-time AI interfaces with streaming responses and rich motion UI.',
        'Bridging Flutter frontends with Python-driven AI/LLM services and scalable APIs.',
        'Driving performance optimization, modular architecture, and cross-platform polish.',
      ],
      stack: ['Flutter', 'Dart', 'Next.js', 'Python', 'AI / LLMs', 'React'],
    ),
  ];

  static const List<PortfolioProject> projects = [
    PortfolioProject(
      id: 'ione-crm',
      title: 'IOne (Informatia One CRM)',
      tagline: 'Unified Business Productivity & CRM App',
      category: 'Flutter',
      accentColor: AppTheme.cyan,
      icon: Icons.hub_rounded,
      description:
          'Production CRM and business productivity app on Google Play Store built with Flutter to help teams manage leads, calls, tasks, attendance, and internal coordination in one place.',
      architectureNote:
          'Modular Flutter architecture with biometric authentication, real-time call/follow-up notifications, and structured CRM workflows.',
      features: [
        'Lead, contact & company record management with comments and mentions',
        'Call scheduling, follow-up tracking & call-related notifications',
        'Daily task organization, bug tracking & feedback reporting',
        'Employee attendance tracking & biometric sign-in support',
      ],
      stack: ['Flutter', 'Dart', 'REST APIs', 'Biometric Auth', 'Play Store'],
      repoUrl: githubUrl,
      liveUrl:
          'https://play.google.com/store/apps/details?id=com.saiashirwad.informatiaOne&hl=en_IN',
    ),
    PortfolioProject(
      id: 'dermx',
      title: 'DermX',
      tagline: 'Flutter Web & Python AI Platform',
      category: 'Web + Python',
      accentColor: AppTheme.magenta,
      icon: Icons.biotech_rounded,
      description:
          'Web application built at Informatia AI combining a responsive Flutter Web frontend with Python-powered backend services and AI workflows.',
      architectureNote:
          'Flutter Web client communicating with Python APIs for fast, responsive data processing and interactive UI workflows.',
      features: [
        'Responsive Flutter Web interface built for desktop and mobile browsers',
        'Python-powered backend processing and API integration',
        'Streamlined clinical/diagnostic workflow UI with clean state management',
      ],
      stack: ['Flutter Web', 'Dart', 'Python', 'REST APIs'],
      repoUrl: githubUrl,
      liveUrl: 'https://derm-x.informatia.ai/',
    ),
  ];

  static const List<AchievementItem> achievements = [
    AchievementItem(
      title: 'B.Sc. Information Technology',
      subtitle: 'Viva College, Virar',
      detail:
          'Completed Bachelor of Science in Information Technology, building strong fundamentals in software engineering and CS.',
      icon: Icons.school_rounded,
      color: AppTheme.emerald,
    ),
    AchievementItem(
      title: 'Production Industry Experience',
      subtitle: 'Stew Digital & Informatia AI',
      detail:
          'Hands-on delivery across agency mobile apps (6 months) and current AI-driven product engineering.',
      icon: Icons.rocket_launch_rounded,
      color: AppTheme.cyan,
    ),
    AchievementItem(
      title: 'Multi-Stack Versatility',
      subtitle: 'Mobile + Web + AI',
      detail:
          'Fluent across Flutter, Dart, React Native, React, Next.js, JavaScript, and Python.',
      icon: Icons.layers_rounded,
      color: AppTheme.indigo,
    ),
    AchievementItem(
      title: 'Custom 3D & Motion UI',
      subtitle: '60fps Flutter Canvas',
      detail:
          'Specialized in turning standard UIs into memorable, interactive 3D and motion-driven experiences.',
      icon: Icons.view_in_ar_rounded,
      color: AppTheme.magenta,
    ),
  ];

  static const List<HobbyItem> hobbies = [
    HobbyItem(
      title: 'Coding',
      tagline: 'Side projects, 3D UI experiments & shipping new ideas',
      icon: Icons.terminal_rounded,
      color: AppTheme.cyan,
    ),
    HobbyItem(
      title: 'Gaming',
      tagline: 'Competitive strategy, fast reflexes & immersive worlds',
      icon: Icons.sports_esports_rounded,
      color: AppTheme.indigo,
    ),
    HobbyItem(
      title: 'Workout',
      tagline: 'Strength training, discipline & daily consistency',
      icon: Icons.fitness_center_rounded,
      color: AppTheme.emerald,
    ),
    HobbyItem(
      title: 'Bike Riding',
      tagline: 'Open roads, coastal rides & clearing the mind',
      icon: Icons.two_wheeler_rounded,
      color: AppTheme.amber,
    ),
  ];
}
