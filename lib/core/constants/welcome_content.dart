import 'package:flutter/material.dart';

/// Immutable data model for a Welcome onboarding feature card.
class WelcomeFeatureItem {
  const WelcomeFeatureItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;
}

/// Centralized copy and feature items for the Welcome onboarding screen.
abstract final class WelcomeContent {
  static const String heroHeadline = 'Find your therapist. Breathe easier.';
  static const String heroSubtitle =
      'Verified therapists, a private space to work together, and Zemede, your AI wellness companion.';
  static const String getStartedLabel = 'Get started';
  static const String logInLabel = 'Log in';
  static const String learnMoreLabel = 'Learn more';

  static const String sectionTitle = 'What Efoy does';
  static const String sectionIntro =
      'Efoy brings verified therapists and a private place to work together into one calm space, with Zemede, an AI wellness companion, to support you between sessions.';

  static const List<WelcomeFeatureItem> features = [
    WelcomeFeatureItem(
      icon: Icons.verified_user_outlined,
      title: 'Verified therapists',
      description:
          'Find licensed professionals who have been checked by our team, and reach out to the one who feels right for you.',
    ),
    WelcomeFeatureItem(
      icon: Icons.forum_outlined,
      title: 'A private space to work together',
      description:
          'Your own workspace with your therapist for exercises, journaling, messages, and appointments.',
    ),
    WelcomeFeatureItem(
      icon: Icons.spa_outlined,
      title: 'Zemede, your wellness companion',
      description:
          'A gentle AI companion for check-ins that you choose to start. It supports you; it does not replace your therapist.',
    ),
    WelcomeFeatureItem(
      icon: Icons.shield_outlined,
      title: 'Your privacy comes first',
      description:
          'You decide what to share and with whom. Nothing starts without your consent.',
    ),
  ];

  static const String howItWorksTitle = 'How it works';
  static const List<String> howItWorksSteps = [
    'Tell us what you\'re going through',
    'Find a therapist who fits',
    'Work together in your private space',
  ];
}
