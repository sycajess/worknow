import 'package:flutter/material.dart';

import '../../../../core/media/listing_image_upload_tile.dart';
import '../validation/employer_profile_form_validators.dart';
import 'employer_profile_section_card.dart';
import 'employer_profile_text_field.dart';

class EmployerCompanySection extends StatelessWidget {
  const EmployerCompanySection({
    required this.companyName,
    required this.location,
    required this.description,
    required this.logoUrl,
    required this.isUploadingLogo,
    required this.logoUploadProgress,
    required this.onPickLogo,
    required this.onRemoveLogo,
    required this.onCompanyNameChanged,
    required this.onLocationChanged,
    required this.onDescriptionChanged,
    this.logoErrorMessage,
    super.key,
  });

  final String companyName;
  final String location;
  final String description;
  final String logoUrl;
  final bool isUploadingLogo;
  final double logoUploadProgress;
  final VoidCallback onPickLogo;
  final VoidCallback onRemoveLogo;
  final ValueChanged<String> onCompanyNameChanged;
  final ValueChanged<String> onLocationChanged;
  final ValueChanged<String> onDescriptionChanged;
  final String? logoErrorMessage;

  @override
  Widget build(BuildContext context) {
    return EmployerProfileSectionCard(
      title: 'Company information',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListingImageUploadTile(
            label: 'Company logo',
            hint:
                'Shown on your job listings when a job has no custom photo.',
            imageUrl: logoUrl,
            fallbackLabel: companyName,
            isUploading: isUploadingLogo,
            uploadProgress: logoUploadProgress,
            onPick: onPickLogo,
            onRemove: onRemoveLogo,
            useEmployerDarkStyle: true,
          ),
          if (logoErrorMessage != null && logoErrorMessage!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              logoErrorMessage!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 14),
          EmployerProfileTextField(
            label: 'Company name',
            initialValue: companyName,
            onChanged: onCompanyNameChanged,
            validator: (v) => EmployerProfileFormValidators.requiredField(
              v,
              label: 'Company name',
            ),
          ),
          const SizedBox(height: 10),
          EmployerProfileTextField(
            label: 'Location',
            initialValue: location,
            onChanged: onLocationChanged,
            validator: (v) => EmployerProfileFormValidators.requiredField(
              v,
              label: 'Location',
            ),
          ),
          const SizedBox(height: 10),
          EmployerProfileTextField(
            label: 'Description',
            initialValue: description,
            onChanged: onDescriptionChanged,
            maxLines: 3,
            validator: (v) => EmployerProfileFormValidators.requiredField(
              v,
              label: 'Description',
            ),
          ),
        ],
      ),
    );
  }
}

