import 'package:flutter_test/flutter_test.dart';
import 'package:worknow/features/ratings/domain/rating_participant_policy.dart';

void main() {
  group('RatingParticipantPolicy', () {
    test('allows when both uids in set', () {
      expect(
        RatingParticipantPolicy.bothAreMatchParticipants({'a', 'b'}, 'a', 'b'),
        isTrue,
      );
    });

    test('rejects when ratee missing', () {
      expect(
        RatingParticipantPolicy.bothAreMatchParticipants({'a'}, 'a', 'b'),
        isFalse,
      );
    });

    test('trims whitespace', () {
      expect(
        RatingParticipantPolicy.bothAreMatchParticipants(
          {'x', 'y'},
          ' x ',
          'y',
        ),
        isTrue,
      );
    });
  });
}
