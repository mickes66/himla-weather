import 'package:flutter_test/flutter_test.dart';
import 'package:vader/data/links.dart';

void main() {
  test('feedbackens versionsrad säger vilket bygge som skrev', () {
    expect(feedbackVersion('2.0.4', tester: true, play: false), '2.0.4-test');
    expect(feedbackVersion('2.0.4', tester: false, play: true), '2.0.4-play');
    expect(feedbackVersion('2.0.4', tester: false, play: false), '2.0.4');
  });
}
