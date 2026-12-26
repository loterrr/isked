import Dexie, { type EntityTable } from 'dexie';
import type {
  Assignment,
  AttendanceLog,
  Grade,
  ImportRecord,
  Schedule,
  ScheduleEntry,
  ShiftPatternSchedule,
  StudySession,
  UserPreference,
} from '../types/models';

export class IskedDatabase extends Dexie {
  schedules!: EntityTable<Schedule, 'id'>;
  scheduleEntries!: EntityTable<ScheduleEntry, 'id'>;
  imports!: EntityTable<ImportRecord, 'id'>;
  userPreferences!: EntityTable<UserPreference, 'id'>;
  attendanceLogs!: EntityTable<AttendanceLog, 'id'>;
  attendanceLogDuplicates!: EntityTable<AttendanceLog, 'id'>;
  assignments!: EntityTable<Assignment, 'id'>;
  grades!: EntityTable<Grade, 'id'>;
  studySessions!: EntityTable<StudySession, 'id'>;
  shiftPatterns!: EntityTable<ShiftPatternSchedule, 'id'>;

  constructor(name = 'isked_web_db') {
    super(name);
    this.version(1).stores({
      schedules: 'id, isActive, createdAt',
      scheduleEntries: 'id, scheduleId, dayOfWeek',
      imports: 'id, scheduleId, createdAt',
      userPreferences: 'id',
      attendanceLogs: 'id, &[entryId+date], entryId, date',
      attendanceLogDuplicates: 'id, entryId, date',
      assignments: 'id, scheduleId, dueDate, isCompleted',
      grades: 'id, scheduleId, term',
      studySessions: 'id, scheduleEntryId, completedAt',
      shiftPatterns: 'id, isActive, startDate, createdAt',
    });
  }
}

export const db = new IskedDatabase();

export const DEFAULT_USER_PREFERENCES: UserPreference = {
  id: 1,
  themeMode: 'light',
  timeFormat: '12h',
  weekStartsMonday: true,
  defaultScheduleView: 'week',
  notify30Min: true,
  notify15Min: false,
  notify10Min: true,
  notify5Min: false,
  notifyAtStart: false,
};

export async function ensureDefaultPreferences(): Promise<UserPreference> {
  const existing = await db.userPreferences.get(1);
  if (existing) return existing;
  await db.userPreferences.put(DEFAULT_USER_PREFERENCES);
  return DEFAULT_USER_PREFERENCES;
}
