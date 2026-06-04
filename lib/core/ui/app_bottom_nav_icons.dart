import 'package:flutter/material.dart';

/// Outlined (idle) and filled (active) pairs for the curved bottom nav.
class NavIconPair {
  const NavIconPair({required this.outlined, required this.filled});

  final IconData outlined;
  final IconData filled;
}

/// Material Symbols–style icons for worker and employer bottom navigation.
abstract final class AppBottomNavIcons {
  // Worker
  static const workerLikes = NavIconPair(
    outlined: Icons.favorite_outline_rounded,
    filled: Icons.favorite_rounded,
  );

  static const workerChats = NavIconPair(
    outlined: Icons.chat_bubble_outline_rounded,
    filled: Icons.chat_bubble_rounded,
  );

  static const workerDiscover = NavIconPair(
    outlined: Icons.travel_explore_outlined,
    filled: Icons.travel_explore_rounded,
  );

  static const workerWork = NavIconPair(
    outlined: Icons.event_available_outlined,
    filled: Icons.event_available_rounded,
  );

  static const workerProfile = NavIconPair(
    outlined: Icons.person_outline_rounded,
    filled: Icons.person_rounded,
  );

  // Employer
  static const employerTalent = NavIconPair(
    outlined: Icons.groups_outlined,
    filled: Icons.groups_rounded,
  );

  static const employerChat = NavIconPair(
    outlined: Icons.chat_bubble_outline_rounded,
    filled: Icons.chat_bubble_rounded,
  );

  static const employerJobs = NavIconPair(
    outlined: Icons.work_outline_rounded,
    filled: Icons.work_rounded,
  );

  static const employerShifts = NavIconPair(
    outlined: Icons.schedule_outlined,
    filled: Icons.schedule_rounded,
  );

  static const employerCompany = NavIconPair(
    outlined: Icons.apartment_outlined,
    filled: Icons.apartment_rounded,
  );
}
