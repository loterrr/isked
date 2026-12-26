import { db } from './db';
import { EVENT_PALETTE } from '../domain/colorUtils';
import { newId } from './repositories';

export async function loadSampleSchedule(): Promise<string> {
  const now = new Date();
  const nowIso = now.toISOString();
  const scheduleId = newId();

  const plusDaysIso = (days: number, hour: number, minute: number) => {
    const dt = new Date(now.getFullYear(), now.getMonth(), now.getDate() + days, hour, minute, 0, 0);
    return dt.toISOString();
  };

  await db.transaction(
    'rw',
    [db.schedules, db.scheduleEntries, db.assignments, db.grades, db.studySessions],
    async () => {
      await db.schedules.add({
        id: scheduleId,
        title: '1st Semester 2026–2027',
        description: 'Sample university class timetable',
        academicYear: '2026-2027',
        term: '1st Semester',
        startDate: '2026-08-17',
        endDate: '2026-12-18',
        isActive: true,
        createdAt: nowIso,
        updatedAt: nowIso,
      });

      const sampleClasses = [
        {
          title: 'CS 201 · Data Structures & Algorithms',
          dayOfWeek: 1,
          startTime: '08:00',
          endTime: '09:30',
          location: 'CCS Room 304',
          instructor: 'Prof. Elena Santos',
          category: 'lecture',
          color: EVENT_PALETTE[0],
        },
        {
          title: 'CS 201L · DSA Laboratory',
          dayOfWeek: 3,
          startTime: '08:00',
          endTime: '11:00',
          location: 'Tech Lab 2',
          instructor: 'Prof. Elena Santos',
          category: 'lab',
          color: EVENT_PALETTE[1],
        },
        {
          title: 'MATH 105 · Discrete Mathematics',
          dayOfWeek: 2,
          startTime: '10:00',
          endTime: '11:30',
          location: 'Science Hall 210',
          instructor: 'Dr. Marco Reyes',
          category: 'lecture',
          color: EVENT_PALETTE[4],
        },
        {
          title: 'MATH 105 · Discrete Mathematics',
          dayOfWeek: 4,
          startTime: '10:00',
          endTime: '11:30',
          location: 'Science Hall 210',
          instructor: 'Dr. Marco Reyes',
          category: 'lecture',
          color: EVENT_PALETTE[4],
        },
        {
          title: 'CS 204 · Database Systems',
          dayOfWeek: 1,
          startTime: '13:30',
          endTime: '15:00',
          location: 'CCS Room 208',
          instructor: 'Prof. Carla Mendoza',
          category: 'lecture',
          color: EVENT_PALETTE[2],
        },
        {
          title: 'CS 204 · Database Systems',
          dayOfWeek: 5,
          startTime: '13:30',
          endTime: '15:00',
          location: 'CCS Room 208',
          instructor: 'Prof. Carla Mendoza',
          category: 'lecture',
          color: EVENT_PALETTE[2],
        },
        {
          title: 'GE 108 · Ethics & Computing',
          dayOfWeek: 6,
          startTime: '09:00',
          endTime: '12:00',
          location: 'Main Building 105',
          instructor: 'Prof. Rafael Cruz',
          category: 'seminar',
          color: EVENT_PALETTE[5],
        },
      ];

      await db.scheduleEntries.bulkAdd(
        sampleClasses.map((item) => ({
          id: newId(),
          scheduleId,
          title: item.title,
          description: null,
          dayOfWeek: item.dayOfWeek,
          startTime: item.startTime,
          endTime: item.endTime,
          location: item.location,
          instructor: item.instructor,
          category: item.category,
          color: item.color,
          recurrenceRule: null,
          isAllDay: false,
          createdAt: nowIso,
          updatedAt: nowIso,
        })),
      );

      await db.assignments.bulkAdd([
        {
          id: newId(),
          title: 'Binary Tree Balancing Lab',
          subjectTitle: 'CS 201 · Data Structures & Algorithms',
          dueDate: plusDaysIso(2, 23, 59),
          type: 'assignment',
          isCompleted: false,
          scheduleId,
          createdAt: nowIso,
          updatedAt: nowIso,
        },
        {
          id: newId(),
          title: 'SQL Normalization Quiz',
          subjectTitle: 'CS 204 · Database Systems',
          dueDate: plusDaysIso(4, 13, 30),
          type: 'quiz',
          isCompleted: false,
          scheduleId,
          createdAt: nowIso,
          updatedAt: nowIso,
        },
        {
          id: newId(),
          title: 'Midterm Graph Theory Exam',
          subjectTitle: 'MATH 105 · Discrete Mathematics',
          dueDate: plusDaysIso(9, 10, 0),
          type: 'exam',
          isCompleted: false,
          scheduleId,
          createdAt: nowIso,
          updatedAt: nowIso,
        },
      ]);

      await db.grades.bulkAdd([
        {
          id: newId(),
          scheduleId: null,
          subjectTitle: 'Programming Fundamentals',
          courseCode: 'CS 101',
          grade: 1.25,
          units: 3,
          term: '1st Sem 2025-2026',
          isPassed: true,
          createdAt: '2025-12-15T10:00:00.000Z',
          updatedAt: '2025-12-15T10:00:00.000Z',
        },
        {
          id: newId(),
          scheduleId: null,
          subjectTitle: 'Calculus 1',
          courseCode: 'MATH 101',
          grade: 1.5,
          units: 3,
          term: '1st Sem 2025-2026',
          isPassed: true,
          createdAt: '2025-12-16T10:00:00.000Z',
          updatedAt: '2025-12-16T10:00:00.000Z',
        },
        {
          id: newId(),
          scheduleId: null,
          subjectTitle: 'Object-Oriented Programming',
          courseCode: 'CS 102',
          grade: 1.25,
          units: 3,
          term: '2nd Sem 2025-2026',
          isPassed: true,
          createdAt: '2026-05-15T10:00:00.000Z',
          updatedAt: '2026-05-15T10:00:00.000Z',
        },
        {
          id: newId(),
          scheduleId: null,
          subjectTitle: 'Linear Algebra',
          courseCode: 'MATH 103',
          grade: 1.5,
          units: 3,
          term: '2nd Sem 2025-2026',
          isPassed: true,
          createdAt: '2026-05-16T10:00:00.000Z',
          updatedAt: '2026-05-16T10:00:00.000Z',
        },
      ]);

      await db.studySessions.bulkAdd([
        {
          id: newId(),
          subjectTitle: 'CS 201 · Data Structures & Algorithms',
          courseCode: 'CS 201',
          scheduleEntryId: null,
          durationMinutes: 50,
          sessionType: 'deepFocus50',
          notes: 'Reviewed AVL rotations',
          completedAt: plusDaysIso(-1, 19, 0),
        },
        {
          id: newId(),
          subjectTitle: 'CS 204 · Database Systems',
          courseCode: 'CS 204',
          scheduleEntryId: null,
          durationMinutes: 25,
          sessionType: 'pomodoro25',
          notes: 'BNCF exercises',
          completedAt: plusDaysIso(0, 11, 0),
        },
      ]);
    },
  );

  return scheduleId;
}
