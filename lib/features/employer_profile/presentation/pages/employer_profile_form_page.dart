import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/ui/responsive_content.dart';
import '../controllers/employer_profile_form_controller.dart';
import '../widgets/employer_company_section.dart';
import '../widgets/employer_contact_section.dart';

class EmployerProfileFormPage extends ConsumerStatefulWidget {
  const EmployerProfileFormPage({super.key});

  static const String routeName = 'employer-profile-form';
  static const String routePath = '/employer/profile/form';

  @override
  ConsumerState<EmployerProfileFormPage> createState() =>
      _EmployerProfileFormPageState();
}

class _EmployerProfileFormPageState
    extends ConsumerState<EmployerProfileFormPage> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final formAsync = ref.watch(employerProfileFormControllerProvider);
    final controller = ref.read(employerProfileFormControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Employer Profile')),
      body: formAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Text('Unable to load employer profile: $error'),
        ),
        data: (form) => ResponsiveContent(
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
              EmployerCompanySection(
                companyName: form.companyName,
                location: form.location,
                description: form.description,
                onCompanyNameChanged: controller.updateCompanyName,
                onLocationChanged: controller.updateLocation,
                onDescriptionChanged: controller.updateDescription,
              ),
              const SizedBox(height: 12),
              EmployerContactSection(
                contactName: form.contactName,
                contactEmail: form.contactEmail,
                contactPhone: form.contactPhone,
                onContactNameChanged: controller.updateContactName,
                onContactEmailChanged: controller.updateContactEmail,
                onContactPhoneChanged: controller.updateContactPhone,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (!_formKey.currentState!.validate()) return;
                    final success = await controller.saveOrUpdate();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          success
                              ? (form.hasExistingProfile
                                  ? 'Employer profile updated.'
                                  : 'Employer profile created.')
                              : 'Unable to save employer profile.',
                        ),
                      ),
                    );
                  },
                  child: Text(
                    form.hasExistingProfile ? 'Update profile' : 'Create profile',
                  ),
                ),
              ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
