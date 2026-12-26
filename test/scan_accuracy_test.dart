import 'package:flutter_test/flutter_test.dart';
import 'package:isked/services/extraction/schedule_parser.dart';
import 'package:isked/services/ocr/ocr_service.dart';
import 'package:isked/domain/engine/schedule_validation.dart';

void main() {
  ExtractionResult parse(String text) => ScheduleParser().parse(
    OcrResult(fullText: text, blocks: const [], isSuccess: true),
  );

  test('missing weekday remains unknown and requires correction', () {
    final result = parse('CS 101 Algebra 9:00-10:00 AM');
    expect(result.events.single.day, isNull);
    expect(result.events.single.needsReview, isTrue);
    expect(result.warnings, isNotEmpty);
  });
  test('trailing PM applies to evening start and supports crossing noon', () {
    for (final sample in {
      '7-9 PM': ['19:00', '21:00'],
      '10-1 PM': ['10:00', '13:00'],
      '11-12 PM': ['11:00', '12:00'],
      '12-1 PM': ['12:00', '13:00'],
    }.entries) {
      final event = parse('CS 101 Algebra ${sample.key} Tuesday').events.single;
      expect([event.startTime, event.endTime], sample.value);
    }
  });
  test('zero-padded military time is not changed to afternoon', () {
    final event = parse('CS 101 Algebra 01:00-03:00 Tuesday').events.single;
    expect([event.startTime, event.endTime], ['01:00', '03:00']);
  });
  test('invalid times never become importable', () {
    for (final time in [
      '09:99-10:99',
      '25:00-26:00',
      '10:00-09:00',
      '08:00-08:00',
    ]) {
      final event = parse('CS 101 Algebra $time Tuesday').events.single;
      expect(event.needsReview, isTrue);
      expect(
        ScheduleValidation.validInterval(event.startTime, event.endTime),
        isFalse,
      );
    }
  });
  test('ambiguous meridiem stays marked for confirmation', () {
    final event = parse('CS 101 Algebra 1-3 Tuesday').events.single;
    expect(event.needsReview, isTrue);
    expect(event.confidence, lessThan(0.7));
  });
  test('multi-day tags preserve every day', () {
    expect(parse('CS 101 Algebra 9-10 AM TThS').events.map((e) => e.day), [
      'Tuesday',
      'Thursday',
      'Saturday',
    ]);
    expect(parse('CS 101 Algebra 9-10 AM Mon/Thu').events.map((e) => e.day), [
      'Monday',
      'Thursday',
    ]);
  });
  test('new subjects do not inherit title or room from previous row', () {
    final result = parse(
      'CS 101 Algebra 8-9 AM Monday RM 101\nPhysics 9-10 AM Tuesday\nENG 202 English 10-11 AM Wednesday',
    );
    expect(result.events[1].title, 'Physics');
    expect(result.events[1].location, isNull);
    expect(result.events[2].location, isNull);
  });

  test(
    'weekday continuation preserves subject and does not borrow adjacent day',
    () {
      final continuation = parse(
        'CS 101 Algebra\nMonday 8-9 AM\nTuesday 9-10 AM',
      );
      expect(
        continuation.events.map((e) => e.title),
        everyElement(contains('CS 101')),
      );
      final unknown = parse(
        'CS 101 Algebra 8-9 AM Monday\nENG 202 English 9-10 AM',
      );
      expect(unknown.events.last.day, isNull);
    },
  );
  test('dotted meridiem parses and invalid suffix hours require review', () {
    final dotted = parse(
      'CS 101 Algebra 7:00 p.m.-9:00 p.m. Tuesday',
    ).events.single;
    expect([dotted.startTime, dotted.endTime], ['19:00', '21:00']);
    final invalid = parse('CS 101 Algebra 13-14 PM Tuesday').events.single;
    expect(invalid.needsReview, isTrue);
    expect(invalid.fieldConfidence['invalidMeridiem'], 0.0);
  });
  test('dotted meridiem never supplies a missing weekday', () {
    final event = parse('CS 101 Algebra 9 a.m.-10 a.m.').events.single;
    expect(event.day, isNull);
    expect(event.needsReview, isTrue);
  });
  test('military ranges accept typographic separators', () {
    for (final separator in ['\u2013', '\u2014', '-']) {
      final event = parse(
        'CS 101 Algebra 0800${separator}0900 Tuesday',
      ).events.single;
      expect([event.startTime, event.endTime], ['08:00', '09:00']);
    }
  });
  test('axis grid extracts subjects without inventing their duration', () {
    final lines = [
      OcrLine(text: 'Monday', boundingBox: {'left': 100.0, 'top': 0.0}),
      OcrLine(text: 'Tuesday', boundingBox: {'left': 300.0, 'top': 0.0}),
      OcrLine(text: 'Wednesday', boundingBox: {'left': 500.0, 'top': 0.0}),
      OcrLine(text: '08:00', boundingBox: {'left': 0.0, 'top': 60.0}),
      OcrLine(text: '09:00', boundingBox: {'left': 0.0, 'top': 120.0}),
      OcrLine(
        text: 'CS 101 Algebra',
        boundingBox: {'left': 100.0, 'top': 60.0},
      ),
      OcrLine(
        text: 'ENG 202 English',
        boundingBox: {'left': 300.0, 'top': 60.0},
      ),
    ];
    final result = ScheduleParser().parse(
      OcrResult(
        fullText: lines.map((l) => l.text).join('\n'),
        blocks: lines.map((l) => OcrBlock(text: l.text, lines: [l])).toList(),
        isSuccess: true,
      ),
    );
    expect(result.events, hasLength(2));
    expect(result.events.map((e) => e.day), ['Monday', 'Tuesday']);
    expect(
      result.events.every((e) => e.endTime == null && e.needsReview),
      isTrue,
    );
  });
}
