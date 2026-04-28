class WorkerProfile {
  const WorkerProfile({
    required this.uid,
    required this.name,
    required this.roleInterests,
    required this.skills,
    required this.availability,
    required this.location,
    required this.photoUrl,
    required this.videoUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  final String uid;
  final String name;
  final List<String> roleInterests;
  final List<String> skills;
  final String availability;
  final String location;
  final String? photoUrl;
  final String? videoUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  WorkerProfile copyWith({
    String? uid,
    String? name,
    List<String>? roleInterests,
    List<String>? skills,
    String? availability,
    String? location,
    String? photoUrl,
    String? videoUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool clearPhotoUrl = false,
    bool clearVideoUrl = false,
  }) {
    return WorkerProfile(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      roleInterests: roleInterests ?? this.roleInterests,
      skills: skills ?? this.skills,
      availability: availability ?? this.availability,
      location: location ?? this.location,
      photoUrl: clearPhotoUrl ? null : (photoUrl ?? this.photoUrl),
      videoUrl: clearVideoUrl ? null : (videoUrl ?? this.videoUrl),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
