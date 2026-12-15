import 'package:flutter_test/flutter_test.dart';
import 'package:school_calendar/update_service.dart';

Map<String, dynamic> release(String tag,
        {String url = 'https://github.com/yehorhto/azurcal/releases/tag/v1',
        Object? body = 'Notes'}) =>
    {'tag_name': tag, 'html_url': url, 'body': body};

void main() {
  group('isNewer', () {
    test('compares numbers, not text', () {
      expect(isNewer('1.10.0', '1.9.0'), isTrue);
      expect(isNewer('1.9.0', '1.10.0'), isFalse);
    });
    test('ignores the v prefix and the build number', () {
      expect(isNewer('v1.0.1', '1.0.0+1'), isTrue);
      expect(isNewer('v1.0.0', '1.0.0+5'), isFalse);
    });
    test('equal or shorter versions', () {
      expect(isNewer('1.0.0', '1.0.0'), isFalse);
      expect(isNewer('1.1', '1.0.9'), isTrue);
      expect(isNewer('2', '1.9.9'), isTrue);
    });
    test('garbage never counts as newer', () {
      expect(isNewer('latest', '1.0.0'), isFalse);
    });
  });

  group('shouldCheck', () {
    final now = DateTime(2026, 12, 15, 12);
    test('first time', () => expect(shouldCheck(null, now), isTrue));
    test('less than a day ago', () {
      expect(shouldCheck(now.subtract(const Duration(hours: 23)), now), isFalse);
    });
    test('a day ago', () {
      expect(shouldCheck(now.subtract(const Duration(days: 1)), now), isTrue);
    });
  });

  group('parseRelease', () {
    test('newer release is returned', () {
      final info = parseRelease(release('v1.1.0'), '1.0.0');
      expect(info?.version, '1.1.0');
      expect(info?.notes, 'Notes');
      expect(info?.current, '1.0.0');
    });
    test('same or older release gives nothing', () {
      expect(parseRelease(release('v1.0.0'), '1.0.0'), isNull);
      expect(parseRelease(release('v0.9.0'), '1.0.0'), isNull);
    });
    test('skipped version gives nothing, a newer one still shows', () {
      expect(parseRelease(release('v1.1.0'), '1.0.0', skipped: '1.1.0'), isNull);
      expect(parseRelease(release('v1.2.0'), '1.0.0', skipped: '1.1.0'),
          isNotNull);
    });
    test('only github.com pages are accepted', () {
      expect(parseRelease(release('v2.0.0', url: 'https://evil.example/x'), '1.0.0'),
          isNull);
      expect(parseRelease(release('v2.0.0', url: 'http://github.com/x'), '1.0.0'),
          isNull);
    });
    test('missing fields give nothing, missing notes are fine', () {
      expect(parseRelease({'tag_name': 'v2.0.0'}, '1.0.0'), isNull);
      expect(parseRelease(release('v2.0.0', body: null), '1.0.0')?.notes, '');
    });
  });
}
