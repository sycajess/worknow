import 'package:flutter/material.dart';

class ShiftRatingSubmission {
  const ShiftRatingSubmission({
    required this.score,
    this.reviewText,
  });

  final int score;
  final String? reviewText;
}

Future<ShiftRatingSubmission?> showShiftRatingSheet(BuildContext context) {
  return showModalBottomSheet<ShiftRatingSubmission>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => const _ShiftRatingSheet(),
  );
}

class _ShiftRatingSheet extends StatefulWidget {
  const _ShiftRatingSheet();

  @override
  State<_ShiftRatingSheet> createState() => _ShiftRatingSheetState();
}

class _ShiftRatingSheetState extends State<_ShiftRatingSheet> {
  double _score = 5;
  final TextEditingController _reviewController = TextEditingController();

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reviewLength = _reviewController.text.length;
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Rate this completed shift'),
          const SizedBox(height: 10),
          Text('Score: ${_score.toStringAsFixed(0)}'),
          Slider(
            value: _score,
            min: 1,
            max: 5,
            divisions: 4,
            label: _score.toStringAsFixed(0),
            onChanged: (value) => setState(() => _score = value),
          ),
          TextField(
            controller: _reviewController,
            maxLines: 4,
            maxLength: 500,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Optional written feedback',
              hintText: 'Share anything helpful (optional)',
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Text('$reviewLength/500'),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    Navigator.of(context).pop(
                      ShiftRatingSubmission(
                        score: _score.round(),
                        reviewText: _reviewController.text.trim().isEmpty
                            ? null
                            : _reviewController.text.trim(),
                      ),
                    );
                  },
                  child: const Text('Submit rating'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
