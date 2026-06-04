class SwipeDiscoveryFilters {
  const SwipeDiscoveryFilters({
    required this.maxDistanceKm,
    required this.minPay,
    required this.maxPay,
    required this.roleCategory,
    required this.skills,
    required this.availabilityWindows,
    required this.visaStatus,
    this.experienceLevel,
    this.sectorCategory,
    this.employerLikeJobId,
  });

  factory SwipeDiscoveryFilters.defaults() {
    return const SwipeDiscoveryFilters(
      maxDistanceKm: 50,
      minPay: 0,
      maxPay: 300,
      roleCategory: null,
      skills: <String>{},
      availabilityWindows: <String>{},
      visaStatus: null,
      experienceLevel: null,
      sectorCategory: null,
    );
  }

  final double maxDistanceKm;
  final int minPay;
  final int maxPay;
  final String? roleCategory;
  final Set<String> skills;
  final Set<String> availabilityWindows;
  final String? visaStatus;
  final String? experienceLevel;

  /// Canonical sector id (e.g. 'hospitality'). When set, only jobs/workers
  /// matching this sector are returned (overview Module 3 — advanced filtering).
  final String? sectorCategory;

  /// Employer talent deck: hide workers already swiped for this job only.
  final String? employerLikeJobId;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'schemaVersion': 1,
      'maxDistanceKm': maxDistanceKm,
      'minPay': minPay,
      'maxPay': maxPay,
      'roleCategory': roleCategory,
      'skills': skills.toList(growable: false),
      'availabilityWindows': availabilityWindows.toList(growable: false),
      'visaStatus': visaStatus,
      'experienceLevel': experienceLevel,
      'sectorCategory': sectorCategory,
    };
  }

  static SwipeDiscoveryFilters fromMap(Map<String, dynamic> map) {
    return SwipeDiscoveryFilters(
      maxDistanceKm: (map['maxDistanceKm'] as num?)?.toDouble() ?? 50,
      minPay: (map['minPay'] as num?)?.toInt() ?? 0,
      maxPay: (map['maxPay'] as num?)?.toInt() ?? 300,
      roleCategory: map['roleCategory'] as String?,
      skills: ((map['skills'] as List<dynamic>? ?? const <dynamic>[]))
          .whereType<String>()
          .map((value) => value.trim())
          .where((value) => value.isNotEmpty)
          .toSet(),
      availabilityWindows:
          ((map['availabilityWindows'] as List<dynamic>? ?? const <dynamic>[]))
              .whereType<String>()
              .map((value) => value.trim().toLowerCase())
              .where((value) => value.isNotEmpty)
              .toSet(),
      visaStatus: map['visaStatus'] as String?,
      experienceLevel: map['experienceLevel'] as String?,
      sectorCategory: (map['sectorCategory'] as String?)?.trim().isEmpty == true
          ? null
          : map['sectorCategory'] as String?,
    );
  }

  /// Distance filter applies only after the worker narrows radius in filters.
  bool get hasActiveWorkerDistanceFilter =>
      maxDistanceKm < SwipeDiscoveryFilters.defaults().maxDistanceKm;

  bool get hasActiveFilters =>
      maxDistanceKm < 50 ||
      minPay > 0 ||
      maxPay < 300 ||
      (roleCategory?.trim().isNotEmpty == true) ||
      skills.isNotEmpty ||
      availabilityWindows.isNotEmpty ||
      (visaStatus?.trim().isNotEmpty == true) ||
      (experienceLevel?.trim().isNotEmpty == true) ||
      (sectorCategory?.trim().isNotEmpty == true);

  /// Employer talent discovery: only true after the employer changes filters
  /// from defaults (pay/experience are not used for worker cards).
  bool get hasActiveEmployerDiscoveryFilters {
    final defaults = SwipeDiscoveryFilters.defaults();
    return maxDistanceKm != defaults.maxDistanceKm ||
        (roleCategory?.trim().isNotEmpty == true) ||
        skills.isNotEmpty ||
        availabilityWindows.isNotEmpty ||
        (visaStatus?.trim().isNotEmpty == true) ||
        (sectorCategory?.trim().isNotEmpty == true);
  }

  SwipeDiscoveryFilters copyWith({
    double? maxDistanceKm,
    int? minPay,
    int? maxPay,
    String? roleCategory,
    Set<String>? skills,
    Set<String>? availabilityWindows,
    String? visaStatus,
    String? experienceLevel,
    String? sectorCategory,
    String? employerLikeJobId,
    bool clearRoleCategory = false,
    bool clearSkills = false,
    bool clearAvailabilityWindows = false,
    bool clearVisaStatus = false,
    bool clearExperienceLevel = false,
    bool clearSectorCategory = false,
    bool clearEmployerLikeJobId = false,
  }) {
    return SwipeDiscoveryFilters(
      maxDistanceKm: maxDistanceKm ?? this.maxDistanceKm,
      minPay: minPay ?? this.minPay,
      maxPay: maxPay ?? this.maxPay,
      roleCategory: clearRoleCategory ? null : (roleCategory ?? this.roleCategory),
      skills: clearSkills ? <String>{} : (skills ?? this.skills),
      availabilityWindows: clearAvailabilityWindows
          ? <String>{}
          : (availabilityWindows ?? this.availabilityWindows),
      visaStatus: clearVisaStatus ? null : (visaStatus ?? this.visaStatus),
      experienceLevel:
          clearExperienceLevel ? null : (experienceLevel ?? this.experienceLevel),
      sectorCategory: clearSectorCategory
          ? null
          : (sectorCategory ?? this.sectorCategory),
      employerLikeJobId: clearEmployerLikeJobId
          ? null
          : (employerLikeJobId ?? this.employerLikeJobId),
    );
  }
}

