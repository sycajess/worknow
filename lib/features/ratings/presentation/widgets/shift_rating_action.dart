import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../contracts_payroll/domain/models/shift_log.dart';
import '../providers/rating_providers.dart';
import 'shift_rating_sheet.dart';

class ShiftRatingAction extends ConsumerStatefulWidget {
  const ShiftRatingAction({
    required this.shift,
    required this.raterUid,
    required this.rateeUid,
    super.key,
  });

  final ShiftLog shift;
  final String raterUid;
  final String rateeUid;

  @override
  ConsumerState<ShiftRatingAction> createState() => _ShiftRatingActionState();
}

class _ShiftRatingActionState extends ConsumerState<ShiftRatingAction> {
  var _checking = true;
  var _alreadyRated = false;
  var _submitting = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadRatingState());
  }

  Future<void> _loadRatingState() async {
    final raterUid = widget.raterUid.trim();
    final shiftId = widget.shift.id.trim();
    if (raterUid.isEmpty || shiftId.isEmpty) {
      if (mounted) setState(() => _checking = false);
      return;
    }
    final alreadyRated = await ref.read(ratingRepositoryProvider).hasSubmittedShiftRating(
          shiftId: shiftId,
          raterUid: raterUid,
        );
    if (!mounted) return;
    setState(() {
      _checking = false;
      _alreadyRated = alreadyRated;
    });
  }

  Future<void> _submitRating() async {
    if (_submitting || _alreadyRated) return;
    final submission = await showShiftRatingSheet(context);
    if (submission == null || !mounted) return;

    setState(() => _submitting = true);
    try {
      await ref.read(ratingRepositoryProvider).submitShiftRating(
            raterUid: widget.raterUid.trim(),
            rateeUid: widget.rateeUid.trim(),
            matchId: widget.shift.matchId.trim(),
            shiftId: widget.shift.id.trim(),
            jobId: widget.shift.jobId.trim().isEmpty
                ? null
                : widget.shift.jobId.trim(),
            score: submission.score,
            reviewText: submission.reviewText,
          );
      if (!mounted) return;
      setState(() {
        _alreadyRated = true;
        _submitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thanks for your rating.')),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not submit rating: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const SizedBox(
        height: 36,
        child: Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    if (_alreadyRated) {
      return const Text(
        'Rating submitted',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      );
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: _submitting ? null : _submitRating,
        icon: _submitting
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.star_outline_rounded, size: 18),
        label: const Text('Rate shift'),
      ),
    );
  }
}
