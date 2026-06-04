import 'package:flutter_test/flutter_test.dart';
import 'package:worknow/features/swipe/presentation/utils/swipe_pay_label_formatter.dart';

void main() {
  test('strips tips and tronc suffixes', () {
    expect(
      SwipePayLabelFormatter.forDisplay('£14.50 per hour + tronc share (~£3-5/hr)'),
      '£14.50 per hour',
    );
    expect(
      SwipePayLabelFormatter.forDisplay('\$22/hr + tips'),
      r'$22/hr',
    );
  });

  test('keeps simple pay strings', () {
    expect(
      SwipePayLabelFormatter.forDisplay('\$115,000 - \$135,000 per year'),
      '\$115,000 - \$135,000 per year',
    );
  });
}
