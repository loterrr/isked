import { parseScheduleFromOcr } from '../extraction/scheduleParser';
import { parseScheduleFromText } from '../extraction/csvTextImport';
import { makeRectFromLTWH, type OcrResult } from '../extraction/types';

describe('scheduleParser & csvTextImport', () => {
  it('parses multi-day MWF and TTh study load text with mixed 12h/24h formats', () => {
    const rawText = [
      'Student No: 2026-00142',
      'CS 101 Data Structures MWF 08:00-09:30 Room 302 Prof. Elena Santos',
      'MATH 105 Discrete Math TTh 1:30 PM - 3:00 PM Hall 210 Dr. Marco Reyes',
    ].join('\n');

    const result = parseScheduleFromText(rawText);
    expect(result.events).toHaveLength(5);

    const csDays = result.events
      .filter((e) => e.title?.includes('CS 101'))
      .map((e) => e.day)
      .sort();
    expect(csDays).toEqual(['Friday', 'Monday', 'Wednesday']);

    const math = result.events.filter((e) => e.title?.includes('MATH 105'));
    expect(math.map((e) => e.day).sort()).toEqual(['Thursday', 'Tuesday']);
    expect(math[0].startTime).toBe('13:30');
    expect(math[0].endTime).toBe('15:00');
  });

  it('extracts column-aligned classes from 2D matrix OCR bounding boxes', () => {
    const ocr: OcrResult = {
      isSuccess: true,
      fullText: 'Mon Tue\n08:00-09:30\nAlgorithms\n10:00-11:30\nDatabases',
      warnings: [],
      blocks: [
        {
          text: 'Grid',
          lines: [
            { text: 'Mon', boundingBox: makeRectFromLTWH(100, 20, 80, 24), elements: [] },
            { text: 'Tue', boundingBox: makeRectFromLTWH(300, 20, 80, 24), elements: [] },
            { text: '08:00-09:30', boundingBox: makeRectFromLTWH(90, 90, 100, 20), elements: [] },
            { text: 'Algorithms', boundingBox: makeRectFromLTWH(90, 115, 110, 20), elements: [] },
            { text: '10:00-11:30', boundingBox: makeRectFromLTWH(290, 180, 100, 20), elements: [] },
            { text: 'Databases', boundingBox: makeRectFromLTWH(290, 205, 110, 20), elements: [] },
          ],
        },
      ],
    };

    const result = parseScheduleFromOcr(ocr);
    expect(result.events).toHaveLength(2);
    expect(result.events[0]).toMatchObject({
      title: 'Algorithms',
      day: 'Monday',
      startTime: '08:00',
      endTime: '09:30',
    });
    expect(result.events[1]).toMatchObject({
      title: 'Databases',
      day: 'Tuesday',
      startTime: '10:00',
      endTime: '11:30',
    });
  });

  it('parses quoted CSV rows and handles empty/malformed lines safely', () => {
    const csv = [
      'Title,Day,Start,End,Location,Instructor,Category',
      '"CS 201, Data Structures",Monday,8:00 AM,9:30 AM,CCS 304,Prof. Santos,lecture',
      '"Broken Row",Tuesday,11:00 AM,9:00 AM,Room 1,,class',
    ].join('\n');

    const result = parseScheduleFromText(csv);
    expect(result.events).toHaveLength(2);
    expect(result.events[0]).toMatchObject({
      title: 'CS 201, Data Structures',
      day: 'Monday',
      startTime: '08:00',
      endTime: '09:30',
      needsReview: false,
    });
    expect(result.events[1].needsReview).toBe(true);

    const emptyResult = parseScheduleFromOcr({
      isSuccess: false,
      fullText: '',
      blocks: [],
      warnings: [],
    });
    expect(emptyResult.events).toEqual([]);
    expect(emptyResult.warnings.length).toBeGreaterThan(0);
  });
});
