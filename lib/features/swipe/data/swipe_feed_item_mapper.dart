import '../presentation/models/swipe_profile_card_item.dart';

/// Maps a precomputed `swipe_feed/{userId}/items/{itemId}` document to a deck card.
abstract final class SwipeFeedItemMapper {
  const SwipeFeedItemMapper._();

  static SwipeProfileCardItem fromMap(
    Map<String, dynamic> data, {
    required String documentId,
  }) {
    final cardId = _string(data['id'] ?? data['cardId'] ?? documentId);
    final title = _string(data['title']);
    final employerName = _string(data['employerName'] ?? data['companyName']);
    final salary = _string(data['salary'] ?? data['pay'] ?? data['payLabel']);
    final location = _string(data['location'] ?? data['distanceLabel']);
    final schedule =
        _string(data['schedule'] ?? data['availability'] ?? data['availabilityLabel']);
    final skills = _string(data['skills'] ?? data['skillsLabel'] ?? data['requiredSkills']);
    final image = _nullableString(data['image'] ?? data['imageUrl']);
    final logo = _nullableString(
      data['companyLogoUrl'] ?? data['logoUrl'] ?? data['employerLogoUrl'],
    );
    final role = _string(data['role']);
    final bio = _nullableString(data['bio'] ?? data['description']);
    final subjectUid = _nullableString(data['subjectUid'] ?? data['employerUid']);

    return SwipeProfileCardItem(
      id: cardId.isEmpty ? documentId : cardId,
      title: title.isEmpty ? 'Discovery' : title,
      role: role.isEmpty ? 'Role' : role,
      payLabel: salary.isEmpty ? 'Pay not set' : salary,
      distanceLabel: location.isEmpty ? 'Location available' : location,
      availabilityLabel: schedule.isEmpty ? 'Schedule not set' : schedule,
      skillsLabel: skills.isEmpty ? 'Skills not specified' : skills,
      bio: bio,
      companyName: employerName.isEmpty ? null : employerName,
      imageUrl: image,
      companyLogoUrl: logo,
      ratingLabel: _nullableString(data['ratingLabel']),
      ratingCount: (data['ratingCount'] as num?)?.toInt() ?? 0,
      subjectUid: subjectUid,
      isVerified: data['isVerified'] as bool? ?? false,
      identityBadge: _nullableString(data['identityBadge']),
      visaStatus: _nullableString(data['visaStatus']),
      isReadyNow: data['isReadyNow'] as bool? ?? false,
      readyNowExpiresAtEpochMs:
          (data['readyNowExpiresAtEpochMs'] as num?)?.toInt(),
    );
  }

  static String _string(Object? value) => (value as String? ?? '').trim();

  static String? _nullableString(Object? value) {
    final trimmed = _string(value);
    return trimmed.isEmpty ? null : trimmed;
  }
}
