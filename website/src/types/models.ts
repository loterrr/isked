export type GpaScaleType = 'philippine' | 'us' | 'percentage';

export type ScheduleViewType = 'day' | 'week';

export type ScheduleType = 'class' | 'ojt';

export type OjtDutyMode = 'fixed' | 'rotating';

export interface Schedule {
  id: string;
  title: string;
  description: string | null;
  academicYear: string | null;
  term: string | null;
  startDate: string | null;
  endDate: string | null;
  isActive: boolean;
  scheduleType?: ScheduleType;
  ojtCompany?: string | null;
  ojtRole?: string | null;
  ojtSupervisor?: string | null;
  ojtRequiredMinutes?: number | null;
  ojtCompletedOffsetMinutes?: number | null;
  ojtBreakMinutes?: number | null;
  ojtDutyMode?: OjtDutyMode | null;
  ojtShiftPatternId?: string | null;
  createdAt: string;
  updatedAt: string;
}

export interface ScheduleEntry {
  id: string;
  scheduleId: string;
  title: string;
  description: string | null;
  dayOfWeek: number; // 1=Mon..7=Sun
  startTime: string; // HH:mm
  endTime: string; // HH:mm
  location: string | null;
  instructor: string | null;
  category: string;
  color: number; // 32-bit ARGB int matching Flutter Color.value
  recurrenceRule: string | null;
  isAllDay: boolean;
  createdAt: string;
  updatedAt: string;
}

export interface ImportRecord {
  id: string;
  scheduleId: string | null;
  fileName: string;
  sourceType: 'camera' | 'image' | 'pdf' | 'xlsx' | 'csv' | 'manual' | 'text';
  processingStatus: string;
  rawText: string | null;
  confidence: number | null;
  createdAt: string;
}

export interface UserPreference {
  id: number;
  themeMode: 'light' | 'dark' | 'system';
  timeFormat: '12h' | '24h';
  weekStartsMonday: boolean;
  defaultScheduleView: ScheduleViewType;
  notify30Min: boolean;
  notify15Min: boolean;
  notify10Min: boolean;
  notify5Min: boolean;
  notifyAtStart: boolean;
}

export type AttendanceStatus = 'attended' | 'absent' | 'cancelled';

export interface AttendanceLog {
  id: string;
  entryId: string;
  date: string; // YYYY-MM-DD
  status: AttendanceStatus;
  notes: string | null;
  createdAt: string;
}

export type AssignmentType = 'assignment' | 'exam' | 'quiz' | 'project';

export interface Assignment {
  id: string;
  title: string;
  subjectTitle: string | null;
  dueDate: string; // ISO string
  type: AssignmentType;
  isCompleted: boolean;
  scheduleId: string | null;
  createdAt: string;
  updatedAt: string;
}

export interface Grade {
  id: string;
  scheduleId: string | null;
  subjectTitle: string;
  courseCode: string | null;
  grade: number;
  units: number;
  term: string | null;
  isPassed: boolean;
  createdAt: string;
  updatedAt: string;
}

export type StudyTimerMode =
  | 'pomodoro25'
  | 'deepFocus50'
  | 'custom'
  | 'shortBreak5'
  | 'longBreak15'
  | 'stopwatch';

export interface StudySession {
  id: string;
  subjectTitle: string;
  courseCode: string | null;
  scheduleEntryId: string | null;
  durationMinutes: number;
  sessionType: string;
  notes: string | null;
  completedAt: string;
}

export interface OperationalSettings {
  class_reminders_enabled: boolean;
  reminder_lead_minutes: 5 | 10 | 15 | 30 | 60;
  daily_digest_enabled: boolean;
  auto_mute_enabled: boolean;
  gpa_scale_type: GpaScaleType;
  has_completed_onboarding: boolean;
}

export interface ShiftTypeDef {
  code: string;
  label: string;
  isOff: boolean;
  startTime: string; // HH:mm or empty if OFF
  endTime: string; // HH:mm or empty if OFF
  color: string; // Hex fill color e.g. #BBF7D0
}

export interface ShiftPatternSchedule {
  id: string;
  title: string;
  startDate: string; // YYYY-MM-DD inclusive
  endDate: string; // YYYY-MM-DD inclusive
  weekStartsSunday: boolean;
  legend: ShiftTypeDef[];
  pattern: string[];
  fixedOffDays?: number[]; // ISO weekdays 1=Mon..7=Sun forced OFF (replace mode)
  fixedWeekdayShifts?: Record<string, string>; // ISO weekday "1".."7" -> shift code (replace mode)
  overrides: Record<string, string>; // YYYY-MM-DD -> shift code
  attendanceLogs?: Record<string, AttendanceStatus>; // YYYY-MM-DD -> attendance status
  isActive: boolean;
  createdAt: string;
  updatedAt: string;
}
