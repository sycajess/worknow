import '../../../../core/media/listing_image_resolver.dart';
import '../../../job_posting/domain/models/job_posting.dart';
import '../../../job_posting/domain/models/job_posting_status.dart';
import '../models/swipe_profile_card_item.dart';

/// Maps an employer's [JobPosting] to the swipe card model workers see in discover.
abstract final class JobPostingSwipePreviewMapper {
  static SwipeProfileCardItem toCardItem({
    required JobPosting job,
    String? companyName,
    String? companyLogoUrl,
  }) {
    final company = companyName?.trim();
    return SwipeProfileCardItem(
      id: job.id,
      title: job.title.isEmpty ? 'Job Posting' : job.title,
      role: job.role.isEmpty ? 'General role' : job.role,
      payLabel: job.pay.isEmpty ? 'Pay not set' : job.pay,
      distanceLabel:
          job.location.isEmpty ? 'Location not set' : job.location,
      availabilityLabel:
          job.schedule.isEmpty ? 'Schedule not set' : job.schedule,
      skillsLabel: job.requiredSkills.isEmpty
          ? 'Skills not specified'
          : job.requiredSkills,
      bio: job.description.isEmpty ? null : job.description,
      companyName: company != null && company.isNotEmpty ? company : null,
      imageUrl: ListingImageResolver.resolve(jobImageUrl: job.imageUrl),
      companyLogoUrl: companyLogoUrl,
      subjectUid: job.employerUid.isEmpty ? null : job.employerUid,
      isReadyNow: job.status == JobPostingStatus.active,
    );
  }
}
