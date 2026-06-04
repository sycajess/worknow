import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';



import '../../../../core/job_taxonomy/hospitality_skills.dart';

import '../../../../shared/presentation/widgets/hospitality_skill_chips.dart';

import '../theme/worker_profile_summary_theme.dart';

import '../validation/worker_profile_form_validators.dart';

import 'worker_profile_section_card.dart';

import 'worker_profile_text_field.dart';



class WorkerSkillsInterestsSection extends ConsumerStatefulWidget {

  const WorkerSkillsInterestsSection({

    required this.roleInterestsInput,

    required this.skillsInput,

    required this.onRoleInterestsChanged,

    required this.onSkillsChanged,

    super.key,

  });



  final String roleInterestsInput;

  final String skillsInput;

  final ValueChanged<String> onRoleInterestsChanged;

  final ValueChanged<String> onSkillsChanged;



  @override

  ConsumerState<WorkerSkillsInterestsSection> createState() =>

      _WorkerSkillsInterestsSectionState();

}



class _WorkerSkillsInterestsSectionState

    extends ConsumerState<WorkerSkillsInterestsSection> {

  late Set<String> _selectedSkills;

  final List<String> _customSkills = [];

  final TextEditingController _customSkillController = TextEditingController();



  @override

  void initState() {

    super.initState();

    _selectedSkills = _parseSkills(widget.skillsInput);

  }



  @override

  void didUpdateWidget(covariant WorkerSkillsInterestsSection oldWidget) {

    super.didUpdateWidget(oldWidget);

    if (oldWidget.skillsInput != widget.skillsInput) {

      _selectedSkills = _parseSkills(widget.skillsInput);

    }

  }



  @override

  void dispose() {

    _customSkillController.dispose();

    super.dispose();

  }



  Set<String> _parseSkills(String raw) {

    return raw

        .split(',')

        .map((s) => s.trim())

        .where((s) => s.isNotEmpty)

        .toSet();

  }



  void _syncSkills() {

    widget.onSkillsChanged(_selectedSkills.join(', '));

  }



  void _toggleSkill(String skill) {

    setState(() {

      if (_selectedSkills.contains(skill)) {

        _selectedSkills.remove(skill);

      } else {

        _selectedSkills.add(skill);

      }

    });

    _syncSkills();

  }



  void _addCustomSkill() {

    final raw = _customSkillController.text.trim();

    if (raw.isEmpty) return;

    final normalized = raw.length > 40 ? raw.substring(0, 40) : raw;

    setState(() {

      if (!_customSkills.contains(normalized)) {

        _customSkills.add(normalized);

      }

      _selectedSkills.add(normalized);

      _customSkillController.clear();

    });

    _syncSkills();

  }



  @override

  Widget build(BuildContext context) {

    return WorkerProfileSectionCard(

      title: 'Hospitality interests & skills',

      child: Column(

        mainAxisSize: MainAxisSize.min,

        crossAxisAlignment: CrossAxisAlignment.stretch,

        children: [

          WorkerProfileTextField(

            label: 'Roles you want (hospitality)',

            hintText: 'Barista, Server, Line Cook, Hotel Reception',

            initialValue: widget.roleInterestsInput,

            onChanged: widget.onRoleInterestsChanged,

            validator: (value) => WorkerProfileFormValidators.commaSeparatedList(

              value,

              label: 'Role interests',

            ),

          ),

          const SizedBox(height: 14),

          const Text(

            'Skills',

            style: TextStyle(

              fontSize: 13,

              fontWeight: FontWeight.w600,

              color: WorkerProfileDarkTheme.textMuted,

            ),

          ),

          const SizedBox(height: 4),

          const Text(

            AppBranding.industryTagline,

            style: TextStyle(

              fontSize: 12,

              color: WorkerProfileDarkTheme.textDim,

              height: 1.35,

            ),

          ),

          const SizedBox(height: 10),

          HospitalitySkillChips(

            selected: _selectedSkills,

            onToggle: _toggleSkill,

            customSkills: _customSkills,

            accentColor: WorkerProfileDarkTheme.accentBlue,

            selectedFillColor:

                WorkerProfileDarkTheme.accentBlue.withValues(alpha: 0.22),

            chipBackgroundColor: WorkerProfileDarkTheme.cardElevated,

            customSkillTrailing: Row(

              children: [

                Expanded(

                  child: TextField(

                    controller: _customSkillController,

                    textCapitalization: TextCapitalization.words,

                    style: const TextStyle(

                      color: WorkerProfileDarkTheme.textPrimary,

                      fontSize: 14,

                    ),

                    decoration: InputDecoration(

                      hintText: 'Add hospitality skill…',

                      hintStyle: const TextStyle(

                        color: WorkerProfileDarkTheme.textDim,

                        fontSize: 13,

                      ),

                      filled: true,

                      fillColor: WorkerProfileDarkTheme.cardElevated,

                      border: OutlineInputBorder(

                        borderRadius: BorderRadius.circular(12),

                        borderSide: const BorderSide(

                          color: WorkerProfileDarkTheme.borderSubtle,

                        ),

                      ),

                      enabledBorder: OutlineInputBorder(

                        borderRadius: BorderRadius.circular(12),

                        borderSide: const BorderSide(

                          color: WorkerProfileDarkTheme.borderSubtle,

                        ),

                      ),

                      contentPadding: const EdgeInsets.symmetric(

                        horizontal: 14,

                        vertical: 12,

                      ),

                      isDense: true,

                    ),

                    onSubmitted: (_) => _addCustomSkill(),

                  ),

                ),

                const SizedBox(width: 8),

                IconButton.filled(

                  onPressed: _addCustomSkill,

                  icon: const Icon(Icons.add_rounded),

                  style: IconButton.styleFrom(

                    backgroundColor: WorkerProfileDarkTheme.accentBlue,

                  ),

                ),

              ],

            ),

          ),

        ],

      ),

    );

  }

}

