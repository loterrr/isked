import 'package:flutter_test/flutter_test.dart';
import 'package:isked/services/ocr/ocr_service.dart';
import 'package:isked/services/extraction/schedule_parser.dart';

void main() {
  late ScheduleParser parser;

  setUp(() {
    parser = ScheduleParser();
  });

  group('Universal Multi-Strategy ScheduleParser Tests', () {
    test('Format 1: Standard University Study Load / COR line', () {
      const ocrText =
          'CS 311 Automata and Language Theory 3.0 09:00AM - 12:00PM M LAB 2 Santos, M.';
      final ocrResult = OcrResult(
        fullText: ocrText,
        blocks: [
          OcrBlock(
            text: ocrText,
            lines: [OcrLine(text: ocrText)],
          ),
        ],
        isSuccess: true,
      );

      final result = parser.parse(ocrResult);
      expect(result.events.isNotEmpty, true);
      final event = result.events.first;
      expect(event.day, 'Monday');
      expect(event.startTime, '09:00');
      expect(event.endTime, '12:00');
      expect(event.title?.contains('Automata'), true);
      expect(event.location, 'LAB 2');
    });

    test('Format 2: MWF Multi-day notation expansion', () {
      const ocrText = 'MATH 201 Calculus 2 1:00 PM - 2:30 PM MWF Room 402';
      final ocrResult = OcrResult(
        fullText: ocrText,
        blocks: [
          OcrBlock(
            text: ocrText,
            lines: [OcrLine(text: ocrText)],
          ),
        ],
        isSuccess: true,
      );

      final result = parser.parse(ocrResult);
      expect(result.events.length, 3);
      final days = result.events.map((e) => e.day).toList();
      expect(days, containsAll(['Monday', 'Wednesday', 'Friday']));
      expect(result.events.first.startTime, '13:00');
      expect(result.events.first.endTime, '14:30');
    });

    test('Format 3: TTH Multi-day notation expansion', () {
      const ocrText = 'IT 204 Database Systems 07:30 - 09:00 AM TTH AVR 1';
      final ocrResult = OcrResult(
        fullText: ocrText,
        blocks: [
          OcrBlock(
            text: ocrText,
            lines: [OcrLine(text: ocrText)],
          ),
        ],
        isSuccess: true,
      );

      final result = parser.parse(ocrResult);
      expect(result.events.length, 2);
      final days = result.events.map((e) => e.day).toList();
      expect(days, containsAll(['Tuesday', 'Thursday']));
      expect(result.events.first.startTime, '07:30');
      expect(result.events.first.endTime, '09:00');
    });

    test('Format 4: 24-Hour Military Format', () {
      const ocrText =
          'CHEM101L General Chemistry Lab 13:00 - 16:00 Friday SciBldg';
      final ocrResult = OcrResult(
        fullText: ocrText,
        blocks: [
          OcrBlock(
            text: ocrText,
            lines: [OcrLine(text: ocrText)],
          ),
        ],
        isSuccess: true,
      );

      final result = parser.parse(ocrResult);
      expect(result.events.isNotEmpty, true);
      final event = result.events.first;
      expect(event.day, 'Friday');
      expect(event.startTime, '13:00');
      expect(event.endTime, '16:00');
      expect(event.category, 'lab');
    });

    test('Format 5: Freeform title without course code', () {
      const ocrText =
          'Software Engineering Capstone Defense 02:00 PM - 05:00 PM Wednesday RM 301';
      final ocrResult = OcrResult(
        fullText: ocrText,
        blocks: [
          OcrBlock(
            text: ocrText,
            lines: [OcrLine(text: ocrText)],
          ),
        ],
        isSuccess: true,
      );

      final result = parser.parse(ocrResult);
      expect(result.events.isNotEmpty, true);
      final event = result.events.first;
      expect(event.title?.contains('Software Engineering'), true);
      expect(event.day, 'Wednesday');
      expect(event.startTime, '14:00');
      expect(event.endTime, '17:00');
    });

    test('Format 6: Period as time separator with PM inference', () {
      const ocrText = 'CS 401 Machine Learning 1.00-3.00 pm Thu LAB 1';
      final ocrResult = OcrResult(
        fullText: ocrText,
        blocks: [
          OcrBlock(
            text: ocrText,
            lines: [OcrLine(text: ocrText)],
          ),
        ],
        isSuccess: true,
      );

      final result = parser.parse(ocrResult);
      expect(result.events.isNotEmpty, true);
      final event = result.events.first;
      expect(event.startTime, '13:00');
      expect(event.endTime, '15:00');
      expect(event.day, 'Thursday');
    });

    test('Format 7: Multi-line Block Card and Cross-Noon PM inference', () {
      const ocrText =
          'BIO 101 General Biology\n10:00 - 1:00 PM\nMonday\nSciBldg Rm 204\nDr. Maria Clara';
      final ocrResult = OcrResult(
        fullText: ocrText,
        blocks: [
          OcrBlock(
            text: ocrText,
            lines: [
              OcrLine(text: 'BIO 101 General Biology'),
              OcrLine(text: '10:00 - 1:00 PM'),
              OcrLine(text: 'Monday'),
              OcrLine(text: 'SciBldg Rm 204'),
              OcrLine(text: 'Dr. Maria Clara'),
            ],
          ),
        ],
        isSuccess: true,
      );

      final result = parser.parse(ocrResult);
      expect(result.events.isNotEmpty, true);
      final event = result.events.first;
      expect(event.startTime, '10:00');
      expect(event.endTime, '13:00');
      expect(event.day, 'Monday');
      expect(event.title?.contains('Biology'), true);
      expect(event.instructor?.contains('Maria Clara'), true);
    });

    test(
      'Format 8: Matrix Grid Weekly Calendar with Column Day Headers & Separate Lines',
      () {
        final ocrBlocks = [
          // Headers row (Y=10)
          OcrBlock(
            text: 'Monday',
            lines: [
              OcrLine(text: 'Monday', boundingBox: {'left': 50.0, 'top': 10.0}),
            ],
          ),
          OcrBlock(
            text: 'Wednesday',
            lines: [
              OcrLine(
                text: 'Wednesday',
                boundingBox: {'left': 250.0, 'top': 10.0},
              ),
            ],
          ),
          OcrBlock(
            text: 'Friday',
            lines: [
              OcrLine(
                text: 'Friday',
                boundingBox: {'left': 450.0, 'top': 10.0},
              ),
            ],
          ),
          // Monday Class Box (X=50)
          OcrBlock(
            text: 'CS 101 Intro to CS\n08:00-10:00 AM\nCL 1',
            lines: [
              OcrLine(
                text: 'CS 101 Intro to CS',
                boundingBox: {'left': 50.0, 'top': 50.0},
              ),
              OcrLine(
                text: '08:00-10:00 AM',
                boundingBox: {'left': 50.0, 'top': 70.0},
              ),
              OcrLine(text: 'CL 1', boundingBox: {'left': 50.0, 'top': 90.0}),
            ],
          ),
          // Wednesday Class Box (X=250)
          OcrBlock(
            text: 'ENG 202 Technical Writing\n01:00-03:00 PM\nRM 204',
            lines: [
              OcrLine(
                text: 'ENG 202 Technical Writing',
                boundingBox: {'left': 250.0, 'top': 50.0},
              ),
              OcrLine(
                text: '01:00-03:00 PM',
                boundingBox: {'left': 250.0, 'top': 70.0},
              ),
              OcrLine(
                text: 'RM 204',
                boundingBox: {'left': 250.0, 'top': 90.0},
              ),
            ],
          ),
        ];

        final ocrResult = OcrResult(
          fullText:
              'Monday Wednesday Friday\nCS 101 Intro to CS\n08:00-10:00 AM\nCL 1\nENG 202 Technical Writing\n01:00-03:00 PM\nRM 204',
          blocks: ocrBlocks,
          isSuccess: true,
        );

        final result = parser.parse(ocrResult);
        expect(result.events.length, 2);
        final monEvent = result.events.firstWhere((e) => e.day == 'Monday');
        expect(monEvent.startTime, '08:00');
        expect(monEvent.title?.contains('Intro to CS'), true);
        final wedEvent = result.events.firstWhere((e) => e.day == 'Wednesday');
        expect(wedEvent.startTime, '13:00');
        expect(wedEvent.title?.contains('Technical Writing'), true);
      },
    );

    test('Format 9: Virtual / Online / Hybrid platform location recognition', () {
      const ocrText =
          'IT 312 Cloud Computing 10:00 AM - 11:30 AM TTH ZOOM Online Synchronous';
      final ocrResult = OcrResult(
        fullText: ocrText,
        blocks: [
          OcrBlock(
            text: ocrText,
            lines: [OcrLine(text: ocrText)],
          ),
        ],
        isSuccess: true,
      );

      final result = parser.parse(ocrResult);
      expect(result.events.length, 2);
      expect(result.events.first.location, 'ZOOM');
      expect(result.events.first.startTime, '10:00');
      expect(result.events.first.endTime, '11:30');
    });

    test('Format 10: MTh and WS Multi-day notation expansion', () {
      const ocrText =
          'CS 410 Artificial Intelligence 2:00 PM - 3:30 PM MTh RM 305';
      final ocrResult = OcrResult(
        fullText: ocrText,
        blocks: [
          OcrBlock(
            text: ocrText,
            lines: [OcrLine(text: ocrText)],
          ),
        ],
        isSuccess: true,
      );

      final result = parser.parse(ocrResult);
      expect(result.events.length, 2);
      final days = result.events.map((e) => e.day).toList();
      expect(days, containsAll(['Monday', 'Thursday']));
      expect(result.events.first.startTime, '14:00');
      expect(result.events.first.endTime, '15:30');
    });

    test('Format 11: University Study Load Multi-Row Table (image.png style)', () {
      final ocrBlocks = [
        OcrBlock(
          text:
              'Class Subject Code Subject Description Units Schedule Room Instructor',
          lines: [
            OcrLine(text: 'Class', boundingBox: {'left': 10.0, 'top': 10.0}),
            OcrLine(
              text: 'Subject Code',
              boundingBox: {'left': 60.0, 'top': 10.0},
            ),
            OcrLine(
              text: 'Subject Description',
              boundingBox: {'left': 150.0, 'top': 10.0},
            ),
            OcrLine(text: 'Units', boundingBox: {'left': 300.0, 'top': 10.0}),
            OcrLine(
              text: 'Schedule',
              boundingBox: {'left': 360.0, 'top': 10.0},
            ),
            OcrLine(text: 'Room', boundingBox: {'left': 500.0, 'top': 10.0}),
            OcrLine(
              text: 'Instructor',
              boundingBox: {'left': 650.0, 'top': 10.0},
            ),
          ],
        ),
        OcrBlock(
          text:
              'F41 CS 411 CS Thesis Writing 2 3.0 3-6 pm W IT RM 201 Jesus M. Lindo',
          lines: [
            OcrLine(text: 'F41', boundingBox: {'left': 10.0, 'top': 30.0}),
            OcrLine(text: 'CS 411', boundingBox: {'left': 60.0, 'top': 30.0}),
            OcrLine(
              text: 'CS Thesis Writing 2',
              boundingBox: {'left': 150.0, 'top': 30.0},
            ),
            OcrLine(text: '3.0', boundingBox: {'left': 300.0, 'top': 30.0}),
            OcrLine(
              text: '3-6 pm W',
              boundingBox: {'left': 360.0, 'top': 30.0},
            ),
            OcrLine(
              text: 'IT RM 201',
              boundingBox: {'left': 500.0, 'top': 30.0},
            ),
            OcrLine(
              text: 'Jesus M. Lindo',
              boundingBox: {'left': 650.0, 'top': 30.0},
            ),
          ],
        ),
        OcrBlock(
          text: '8-10 am T IT RM 201 Jesus M. Lindo',
          lines: [
            OcrLine(
              text: '8-10 am T',
              boundingBox: {'left': 360.0, 'top': 50.0},
            ),
            OcrLine(
              text: 'IT RM 201',
              boundingBox: {'left': 500.0, 'top': 50.0},
            ),
            OcrLine(
              text: 'Jesus M. Lindo',
              boundingBox: {'left': 650.0, 'top': 50.0},
            ),
          ],
        ),
        OcrBlock(
          text:
              'F45 CS 413 Networks and Communication 3.0 2-5 pm T IT RM 201 Christopher R. Che',
          lines: [
            OcrLine(text: 'F45', boundingBox: {'left': 10.0, 'top': 70.0}),
            OcrLine(text: 'CS 413', boundingBox: {'left': 60.0, 'top': 70.0}),
            OcrLine(
              text: 'Networks and Communication',
              boundingBox: {'left': 150.0, 'top': 70.0},
            ),
            OcrLine(text: '3.0', boundingBox: {'left': 300.0, 'top': 70.0}),
            OcrLine(
              text: '2-5 pm T',
              boundingBox: {'left': 360.0, 'top': 70.0},
            ),
            OcrLine(
              text: 'IT RM 201',
              boundingBox: {'left': 500.0, 'top': 70.0},
            ),
            OcrLine(
              text: 'Christopher R. Che',
              boundingBox: {'left': 650.0, 'top': 70.0},
            ),
          ],
        ),
        OcrBlock(
          text: '1-3 pm W IT RM Christopher R. Che',
          lines: [
            OcrLine(
              text: '1-3 pm W',
              boundingBox: {'left': 360.0, 'top': 90.0},
            ),
            OcrLine(text: 'IT RM', boundingBox: {'left': 500.0, 'top': 90.0}),
            OcrLine(
              text: 'Christopher R. Che',
              boundingBox: {'left': 650.0, 'top': 90.0},
            ),
          ],
        ),
        OcrBlock(
          text:
              'F47 CS 414 Operating Systems 3.0 2-5 pm M IT LAB 301 Jesus M. Lindo',
          lines: [
            OcrLine(text: 'F47', boundingBox: {'left': 10.0, 'top': 110.0}),
            OcrLine(text: 'CS 414', boundingBox: {'left': 60.0, 'top': 110.0}),
            OcrLine(
              text: 'Operating Systems',
              boundingBox: {'left': 150.0, 'top': 110.0},
            ),
            OcrLine(text: '3.0', boundingBox: {'left': 300.0, 'top': 110.0}),
            OcrLine(
              text: '2-5 pm M',
              boundingBox: {'left': 360.0, 'top': 110.0},
            ),
            OcrLine(
              text: 'IT LAB 301',
              boundingBox: {'left': 500.0, 'top': 110.0},
            ),
            OcrLine(
              text: 'Jesus M. Lindo',
              boundingBox: {'left': 650.0, 'top': 110.0},
            ),
          ],
        ),
        OcrBlock(
          text: '10 am-12 pm Th IT RM 204 Jesus M. Lindo',
          lines: [
            OcrLine(
              text: '10 am-12 pm Th',
              boundingBox: {'left': 360.0, 'top': 130.0},
            ),
            OcrLine(
              text: 'IT RM 204',
              boundingBox: {'left': 500.0, 'top': 130.0},
            ),
            OcrLine(
              text: 'Jesus M. Lindo',
              boundingBox: {'left': 650.0, 'top': 130.0},
            ),
          ],
        ),
        OcrBlock(
          text:
              'F43 CS 412 Human Computer Interaction 1.0 3-4 pm Th IT ACCRED RM Remie-bie D. Andres',
          lines: [
            OcrLine(text: 'F43', boundingBox: {'left': 10.0, 'top': 150.0}),
            OcrLine(text: 'CS 412', boundingBox: {'left': 60.0, 'top': 150.0}),
            OcrLine(
              text: 'Human Computer Interaction',
              boundingBox: {'left': 150.0, 'top': 150.0},
            ),
            OcrLine(text: '1.0', boundingBox: {'left': 300.0, 'top': 150.0}),
            OcrLine(
              text: '3-4 pm Th',
              boundingBox: {'left': 360.0, 'top': 150.0},
            ),
            OcrLine(
              text: 'IT ACCRED RM',
              boundingBox: {'left': 500.0, 'top': 150.0},
            ),
            OcrLine(
              text: 'Remie-bie D. Andres',
              boundingBox: {'left': 650.0, 'top': 150.0},
            ),
          ],
        ),
      ];

      final ocrResult = OcrResult(
        fullText: ocrBlocks.map((b) => b.text).join('\n'),
        blocks: ocrBlocks,
        isSuccess: true,
      );

      final result = parser.parse(ocrResult);
      expect(result.events.length, 7);

      // Verify all 7 classes have rich subject titles, correct days, times, and rooms
      final thesisWed = result.events.firstWhere(
        (e) => e.day == 'Wednesday' && e.startTime == '15:00',
      );
      expect(thesisWed.title?.contains('CS 411'), true);
      expect(thesisWed.endTime, '18:00');
      expect(thesisWed.location, 'IT RM 201');

      final thesisTue = result.events.firstWhere(
        (e) => e.day == 'Tuesday' && e.startTime == '08:00',
      );
      expect(thesisTue.title?.contains('CS 411'), true);
      expect(thesisTue.endTime, '10:00');

      final networksTue = result.events.firstWhere(
        (e) => e.day == 'Tuesday' && e.startTime == '14:00',
      );
      expect(networksTue.title?.contains('CS 413'), true);
      expect(networksTue.endTime, '17:00');

      final osMon = result.events.firstWhere(
        (e) => e.day == 'Monday' && e.startTime == '14:00',
      );
      expect(osMon.title?.contains('CS 414'), true);
      expect(osMon.endTime, '17:00');

      final hciThu = result.events.firstWhere(
        (e) => e.day == 'Thursday' && e.startTime == '15:00',
      );
      expect(hciThu.title?.contains('CS 412'), true);
      expect(hciThu.endTime, '16:00');
    });

    test(
      'Format 12: Reverse Column Order Table (Schedule before Subject Code)',
      () {
        const ocrText =
            '3:00 PM - 5:00 PM MWF CS 201 Data Structures and Algorithms RM 101';
        final ocrResult = OcrResult(
          fullText: ocrText,
          blocks: [
            OcrBlock(
              text: ocrText,
              lines: [OcrLine(text: ocrText)],
            ),
          ],
          isSuccess: true,
        );

        final result = parser.parse(ocrResult);
        expect(result.events.length, 3);
        expect(result.events.first.startTime, '15:00');
        expect(result.events.first.endTime, '17:00');
        expect(result.events.first.title?.contains('Data Structures'), true);
        expect(result.events.first.location, 'RM 101');
      },
    );

    test('Format 13: Card-based LMS Mobile Screen (Canvas / Blackboard style)', () {
      final ocrBlocks = [
        OcrBlock(
          text:
              'IT 401 Cybersecurity\n10:00 AM - 12:00 PM\nFriday\nONLINE\nProf. Alan Turing',
          lines: [
            OcrLine(
              text: 'IT 401 Cybersecurity',
              boundingBox: {'left': 20.0, 'top': 20.0},
            ),
            OcrLine(
              text: '10:00 AM - 12:00 PM',
              boundingBox: {'left': 20.0, 'top': 45.0},
            ),
            OcrLine(text: 'Friday', boundingBox: {'left': 20.0, 'top': 70.0}),
            OcrLine(text: 'ONLINE', boundingBox: {'left': 20.0, 'top': 95.0}),
            OcrLine(
              text: 'Prof. Alan Turing',
              boundingBox: {'left': 20.0, 'top': 120.0},
            ),
          ],
        ),
      ];

      final ocrResult = OcrResult(
        fullText:
            'IT 401 Cybersecurity\n10:00 AM - 12:00 PM\nFriday\nONLINE\nProf. Alan Turing',
        blocks: ocrBlocks,
        isSuccess: true,
      );

      final result = parser.parse(ocrResult);
      expect(result.events.length, 1);
      final event = result.events.first;
      expect(event.title?.contains('Cybersecurity'), true);
      expect(event.day, 'Friday');
      expect(event.startTime, '10:00');
      expect(event.endTime, '12:00');
      expect(event.location, 'ONLINE');
      expect(event.instructor?.contains('Alan Turing'), true);
    });

    test('Format 14: Messy OCR typo corrections (O0, l2, period hours)', () {
      const ocrText = 'GEC 105 Ethics O0:00 - l2:00 nn Tuesday AVR 2';
      final ocrResult = OcrResult(
        fullText: ocrText,
        blocks: [
          OcrBlock(
            text: ocrText,
            lines: [OcrLine(text: ocrText)],
          ),
        ],
        isSuccess: true,
      );

      final result = parser.parse(ocrResult);
      expect(result.events.isNotEmpty, true);
      final event = result.events.first;
      expect(event.day, 'Tuesday');
      expect(event.title?.contains('Ethics'), true);
    });

    test('Format 15: Sat-Sun Weekend Class Schedule', () {
      const ocrText =
          'MBA 501 Strategic Management 8:00 AM - 12:00 PM Sat-Sun Room 501';
      final ocrResult = OcrResult(
        fullText: ocrText,
        blocks: [
          OcrBlock(
            text: ocrText,
            lines: [OcrLine(text: ocrText)],
          ),
        ],
        isSuccess: true,
      );

      final result = parser.parse(ocrResult);
      expect(result.events.length, 2);
      final days = result.events.map((e) => e.day).toList();
      expect(days, containsAll(['Saturday', 'Sunday']));
      expect(result.events.first.startTime, '08:00');
      expect(result.events.first.endTime, '12:00');
    });

    test('Format 16: MTWTHF 5-day daily lecture sequence', () {
      const ocrText = 'PE 101 Physical Fitness 7:00 AM - 8:00 AM MTWTHF GYM';
      final ocrResult = OcrResult(
        fullText: ocrText,
        blocks: [
          OcrBlock(
            text: ocrText,
            lines: [OcrLine(text: ocrText)],
          ),
        ],
        isSuccess: true,
      );

      final result = parser.parse(ocrResult);
      expect(result.events.length, 5);
      final days = result.events.map((e) => e.day).toList();
      expect(
        days,
        containsAll(['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday']),
      );
      expect(result.events.first.location, 'GYM');
    });
  });
}
