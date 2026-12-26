import {
  db,
  DEFAULT_USER_PREFERENCES,
  ensureDefaultPreferences,
} from './db';
import { validateShiftPattern } from '../domain/shiftPatternEngine';
import {
  DEFAULT_OPERATIONAL_SETTINGS,
  writeOperationalSettings,
} from './operationalSettings';
import type {
  Assignment,
  AttendanceLog,
  AttendanceStatus,
  Grade,
  ImportRecord,
  OjtDutyMode,
  Schedule,
  ScheduleEntry,
  ScheduleType,
  ShiftPatternSchedule,
  StudySession,
  UserPreference,
} from '../types/models';

export interface AttendanceStats {
  attended: number;
  absent: number;
  cancelled: number;
  totalLogged: number;
  attendanceRate: number;
}

export function newId(): string {
  if (typeof crypto !== 'undefined' && typeof crypto.randomUUID === 'function') {
    return crypto.randomUUID();
  }
  return `id-${Date.now()}-${Math.random().toString(36).slice(2, 10)}`;
}

// Keep the newest row per (entryId, date) as active and archive older rows for recovery.
export function consolidateAttendanceRows(logs: AttendanceLog[]): {
  active: AttendanceLog[];
  duplicates: AttendanceLog[];
} {
  const byKey = new Map<string, AttendanceLog[]>();
  for (const log of logs) {
    const key = `${log.entryId}\u0000${log.date}`;
    const group = byKey.get(key) ?? [];
    group.push(log);
    byKey.set(key, group);
  }

  const active: AttendanceLog[] = [];
  const duplicates: AttendanceLog[] = [];

  for (const group of byKey.values()) {
    if (group.length === 1) {
      active.push(group[0]);
      continue;
    }
    let winnerIndex = 0;
    for (let i = 1; i < group.length; i++) {
      const currTime = Date.parse(group[i].createdAt) || 0;
      const winTime = Date.parse(group[winnerIndex].createdAt) || 0;
      if (currTime >= winTime) {
        winnerIndex = i;
      }
    }
    for (let i = 0; i < group.length; i++) {
      if (i === winnerIndex) {
        active.push(group[i]);
      } else {
        duplicates.push(group[i]);
      }
    }
  }

  return { active, duplicates };
}

export function computeAttendanceStats(logs: ReadonlyArray<AttendanceLog>): AttendanceStats {
  let attended = 0;
  let absent = 0;
  let cancelled = 0;
  for (const log of logs) {
    if (log.status === 'attended') attended++;
    else if (log.status === 'absent') absent++;
    else if (log.status === 'cancelled') cancelled++;
  }
  const totalLogged = attended + absent;
  const attendanceRate = totalLogged > 0 ? (attended / totalLogged) * 100 : 100;
  return { attended, absent, cancelled, totalLogged, attendanceRate };
}

export async function logAttendance(
  entryId: string,
  date: string,
  status: AttendanceStatus,
  notes?: string | null,
): Promise<void> {
  await db.transaction('rw', db.attendanceLogs, async () => {
    const existing = await db.attendanceLogs
      .where('[entryId+date]')
      .equals([entryId, date])
      .first();

    if (existing) {
      if (existing.status === status && notes === undefined) {
        await db.attendanceLogs.delete(existing.id);
      } else {
        await db.attendanceLogs.update(existing.id, {
          status,
          notes: notes !== undefined ? notes : existing.notes,
        });
      }
      return;
    }

    await db.attendanceLogs.add({
      id: newId(),
      entryId,
      date,
      status,
      notes: notes ?? null,
      createdAt: new Date().toISOString(),
    });
  });
}

async function enforceExclusiveScheduleActivation(
  activeScheduleId: string,
  activeType: ScheduleType,
  linkedShiftPatternId: string | null | undefined,
  now: string,
): Promise<void> {
  const allSchedules = await db.schedules.toArray();
  const linkedOjtPatternIds = new Set<string>();
  for (const s of allSchedules) {
    if (s.id === activeScheduleId || !s.isActive) continue;
    const sType: ScheduleType = s.scheduleType === 'ojt' ? 'ojt' : 'class';
    if (activeType === 'ojt' || sType === 'ojt') {
      await db.schedules.update(s.id, { isActive: false, updatedAt: now });
      if (s.ojtShiftPatternId) {
        linkedOjtPatternIds.add(s.ojtShiftPatternId);
      }
    }
  }
  if (activeType === 'ojt') {
    const patterns = await db.shiftPatterns.toArray();
    for (const p of patterns) {
      const shouldBeActive = Boolean(linkedShiftPatternId && p.id === linkedShiftPatternId);
      if (p.isActive !== shouldBeActive) {
        await db.shiftPatterns.update(p.id, { isActive: shouldBeActive, updatedAt: now });
      }
    }
  } else if (linkedOjtPatternIds.size > 0) {
    for (const pid of linkedOjtPatternIds) {
      await db.shiftPatterns.update(pid, { isActive: false, updatedAt: now });
    }
  }
}

export async function createSchedule(input: {
  id?: string;
  title: string;
  description?: string | null;
  academicYear?: string | null;
  term?: string | null;
  startDate?: string | null;
  endDate?: string | null;
  isActive?: boolean;
  scheduleType?: ScheduleType;
  ojtCompany?: string | null;
  ojtRole?: string | null;
  ojtSupervisor?: string | null;
  ojtRequiredMinutes?: number | null;
  ojtCompletedOffsetMinutes?: number | null;
  ojtBreakMinutes?: number | null;
  ojtDutyMode?: OjtDutyMode | null;
  ojtShiftPatternId?: string | null;
}): Promise<Schedule> {
  const now = new Date().toISOString();
  const scheduleType: ScheduleType = input.scheduleType === 'ojt' ? 'ojt' : 'class';
  const isActive = input.isActive ?? true;
  const schedule: Schedule = {
    id: input.id ?? newId(),
    title: input.title.trim(),
    description: input.description ?? null,
    academicYear: input.academicYear ?? null,
    term: input.term ?? null,
    startDate: input.startDate ?? null,
    endDate: input.endDate ?? null,
    isActive,
    scheduleType,
    ojtCompany: input.ojtCompany ?? null,
    ojtRole: input.ojtRole ?? null,
    ojtSupervisor: input.ojtSupervisor ?? null,
    ojtRequiredMinutes: input.ojtRequiredMinutes ?? null,
    ojtCompletedOffsetMinutes: input.ojtCompletedOffsetMinutes ?? null,
    ojtBreakMinutes: input.ojtBreakMinutes ?? null,
    ojtDutyMode: input.ojtDutyMode ?? null,
    ojtShiftPatternId: input.ojtShiftPatternId ?? null,
    createdAt: now,
    updatedAt: now,
  };
  await db.transaction('rw', [db.schedules, db.shiftPatterns], async () => {
    if (isActive) {
      await enforceExclusiveScheduleActivation(
        schedule.id,
        scheduleType,
        schedule.ojtShiftPatternId,
        now,
      );
    }
    await db.schedules.put(schedule);
  });
  return schedule;
}

export async function createOjtScheduleWithSetup(input: {
  title: string;
  ojtCompany: string;
  ojtRole: string;
  ojtSupervisor?: string | null;
  ojtRequiredMinutes: number;
  ojtCompletedOffsetMinutes?: number;
  ojtBreakMinutes?: number;
  startDate?: string | null;
  endDate?: string | null;
  isActive?: boolean;
  dutyMode: OjtDutyMode;
  fixedConfig?: {
    daysOfWeek: number[];
    startTime: string;
    endTime: string;
    color?: number;
    entryTitle?: string;
    location?: string | null;
  };
  rotatingConfig?: {
    startDate: string;
    endDate: string;
    weekStartsSunday: boolean;
    legend: ShiftPatternSchedule['legend'];
    pattern: string[];
    fixedOffDays?: number[];
    fixedWeekdayShifts?: Record<string, string>;
  };
}): Promise<{ schedule: Schedule; entries: ScheduleEntry[]; shiftPattern: ShiftPatternSchedule | null }> {
  const effectiveStart = input.startDate ?? input.rotatingConfig?.startDate ?? null;
  const effectiveEnd = input.endDate ?? input.rotatingConfig?.endDate ?? null;
  if (effectiveStart && effectiveEnd && effectiveStart > effectiveEnd) {
    throw new Error('Start date must be on or before end date.');
  }

  const now = new Date().toISOString();
  const scheduleId = newId();
  const isActive = input.isActive ?? true;
  let shiftPattern: ShiftPatternSchedule | null = null;
  const entries: ScheduleEntry[] = [];

  if (input.dutyMode === 'rotating' && input.rotatingConfig) {
    const patternErr = validateShiftPattern({
      title: input.title,
      startDate: input.rotatingConfig.startDate,
      endDate: input.rotatingConfig.endDate,
      legend: input.rotatingConfig.legend,
      pattern: input.rotatingConfig.pattern,
      fixedOffDays: input.rotatingConfig.fixedOffDays,
      fixedWeekdayShifts: input.rotatingConfig.fixedWeekdayShifts,
    });
    if (patternErr) {
      throw new Error(patternErr);
    }
    const patternId = newId();
    shiftPattern = {
      id: patternId,
      title: input.title.trim(),
      startDate: input.rotatingConfig.startDate,
      endDate: input.rotatingConfig.endDate,
      weekStartsSunday: input.rotatingConfig.weekStartsSunday,
      legend: input.rotatingConfig.legend,
      pattern: input.rotatingConfig.pattern,
      fixedOffDays: input.rotatingConfig.fixedOffDays,
      fixedWeekdayShifts: input.rotatingConfig.fixedWeekdayShifts,
      overrides: {},
      attendanceLogs: {},
      isActive,
      createdAt: now,
      updatedAt: now,
    };
  } else if (input.dutyMode === 'fixed' && input.fixedConfig) {
    const uniqueDays = [...new Set(input.fixedConfig.daysOfWeek)]
      .filter((d) => Number.isInteger(d) && d >= 1 && d <= 7)
      .sort((a, b) => a - b);
    for (const day of uniqueDays) {
      entries.push({
        id: newId(),
        scheduleId,
        title: (input.fixedConfig.entryTitle || input.ojtRole || 'OJT Duty').trim(),
        description: null,
        dayOfWeek: day,
        startTime: input.fixedConfig.startTime,
        endTime: input.fixedConfig.endTime,
        location: input.fixedConfig.location ?? input.ojtCompany.trim(),
        instructor: input.ojtSupervisor?.trim() || null,
        category: 'ojt',
        color: input.fixedConfig.color ?? 0xff00c9a7,
        recurrenceRule: null,
        isAllDay: false,
        createdAt: now,
        updatedAt: now,
      });
    }
  }

  const schedule: Schedule = {
    id: scheduleId,
    title: input.title.trim(),
    description: null,
    academicYear: null,
    term: null,
    startDate: input.startDate ?? shiftPattern?.startDate ?? null,
    endDate: input.endDate ?? shiftPattern?.endDate ?? null,
    isActive,
    scheduleType: 'ojt',
    ojtCompany: input.ojtCompany.trim() || null,
    ojtRole: input.ojtRole.trim() || null,
    ojtSupervisor: input.ojtSupervisor?.trim() || null,
    ojtRequiredMinutes: Math.max(0, Math.round(input.ojtRequiredMinutes)),
    ojtCompletedOffsetMinutes: Math.max(0, Math.round(input.ojtCompletedOffsetMinutes ?? 0)),
    ojtBreakMinutes: Math.max(0, Math.round(input.ojtBreakMinutes ?? 60)),
    ojtDutyMode: input.dutyMode,
    ojtShiftPatternId: shiftPattern?.id ?? null,
    createdAt: now,
    updatedAt: now,
  };

  await db.transaction(
    'rw',
    [db.schedules, db.scheduleEntries, db.shiftPatterns],
    async () => {
      if (isActive) {
        await enforceExclusiveScheduleActivation(scheduleId, 'ojt', shiftPattern?.id, now);
      }
      if (shiftPattern) {
        await db.shiftPatterns.put(shiftPattern);
      }
      await db.schedules.put(schedule);
      if (entries.length > 0) {
        await db.scheduleEntries.bulkPut(entries);
      }
    },
  );

  return { schedule, entries, shiftPattern };
}

export async function updateSchedule(
  id: string,
  patch: Partial<Omit<Schedule, 'id' | 'createdAt'>>,
): Promise<void> {
  await db.schedules.update(id, { ...patch, updatedAt: new Date().toISOString() });
}

export async function toggleScheduleActive(id: string, isActive: boolean): Promise<void> {
  const now = new Date().toISOString();
  await db.transaction('rw', [db.schedules, db.shiftPatterns], async () => {
    const target = await db.schedules.get(id);
    if (!target) return;
    const targetType: ScheduleType = target.scheduleType === 'ojt' ? 'ojt' : 'class';
    if (isActive) {
      await enforceExclusiveScheduleActivation(id, targetType, target.ojtShiftPatternId, now);
    } else if (target.ojtShiftPatternId) {
      await db.shiftPatterns.update(target.ojtShiftPatternId, {
        isActive: false,
        updatedAt: now,
      });
    }
    await db.schedules.update(id, { isActive, updatedAt: now });
  });
}

export async function deleteEntryCascade(entryId: string): Promise<void> {
  await db.transaction(
    'rw',
    [db.scheduleEntries, db.attendanceLogs, db.attendanceLogDuplicates, db.studySessions],
    async () => {
      await db.attendanceLogs.where('entryId').equals(entryId).delete();
      await db.attendanceLogDuplicates.where('entryId').equals(entryId).delete();
      const linkedSessions = await db.studySessions.where('scheduleEntryId').equals(entryId).toArray();
      for (const session of linkedSessions) {
        await db.studySessions.update(session.id, { scheduleEntryId: null });
      }
      await db.scheduleEntries.delete(entryId);
    },
  );
}

export async function deleteScheduleCascade(scheduleId: string): Promise<void> {
  await db.transaction(
    'rw',
    [
      db.schedules,
      db.scheduleEntries,
      db.attendanceLogs,
      db.attendanceLogDuplicates,
      db.studySessions,
      db.imports,
      db.assignments,
      db.grades,
      db.shiftPatterns,
    ],
    async () => {
      const target = await db.schedules.get(scheduleId);
      const entries = await db.scheduleEntries.where('scheduleId').equals(scheduleId).toArray();
      const entryIds = entries.map((e) => e.id);

      if (entryIds.length > 0) {
        await db.attendanceLogs.where('entryId').anyOf(entryIds).delete();
        await db.attendanceLogDuplicates.where('entryId').anyOf(entryIds).delete();
        const sessions = await db.studySessions.where('scheduleEntryId').anyOf(entryIds).toArray();
        for (const s of sessions) {
          await db.studySessions.update(s.id, { scheduleEntryId: null });
        }
        await db.scheduleEntries.bulkDelete(entryIds);
      }

      const imports = await db.imports.where('scheduleId').equals(scheduleId).toArray();
      for (const imp of imports) {
        await db.imports.update(imp.id, { scheduleId: null });
      }
      const assignments = await db.assignments.where('scheduleId').equals(scheduleId).toArray();
      for (const a of assignments) {
        await db.assignments.update(a.id, { scheduleId: null });
      }
      const grades = await db.grades.where('scheduleId').equals(scheduleId).toArray();
      for (const g of grades) {
        await db.grades.update(g.id, { scheduleId: null });
      }
      if (target?.ojtShiftPatternId) {
        await db.shiftPatterns.delete(target.ojtShiftPatternId);
      }
      await db.schedules.delete(scheduleId);
    },
  );
}

export async function upsertEntry(
  input: Omit<ScheduleEntry, 'id' | 'createdAt' | 'updatedAt'> & { id?: string },
): Promise<ScheduleEntry> {
  const now = new Date().toISOString();
  const existing = input.id ? await db.scheduleEntries.get(input.id) : undefined;
  const entry: ScheduleEntry = {
    ...input,
    id: input.id ?? newId(),
    title: input.title.trim(),
    createdAt: existing?.createdAt ?? now,
    updatedAt: now,
  };
  await db.scheduleEntries.put(entry);
  return entry;
}

export async function saveImportedSchedule(params: {
  schedule: Omit<Schedule, 'id' | 'createdAt' | 'updatedAt'>;
  entries: Array<Omit<ScheduleEntry, 'id' | 'scheduleId' | 'createdAt' | 'updatedAt'>>;
  importRecord: Omit<ImportRecord, 'id' | 'scheduleId' | 'createdAt'>;
}): Promise<string> {
  const now = new Date().toISOString();
  const scheduleId = newId();
  const importId = newId();

  await db.transaction(
    'rw',
    [db.schedules, db.scheduleEntries, db.imports, db.shiftPatterns],
    async () => {
      const scheduleType: ScheduleType = params.schedule.scheduleType === 'ojt' ? 'ojt' : 'class';
      if (params.schedule.isActive) {
        await enforceExclusiveScheduleActivation(
          scheduleId,
          scheduleType,
          params.schedule.ojtShiftPatternId,
          now,
        );
      }
      await db.schedules.add({
        ...params.schedule,
        scheduleType,
        id: scheduleId,
        title: params.schedule.title.trim(),
        createdAt: now,
        updatedAt: now,
      });
    const entryRows: ScheduleEntry[] = params.entries.map((item) => ({
      ...item,
      id: newId(),
      scheduleId,
      createdAt: now,
      updatedAt: now,
    }));
    await db.scheduleEntries.bulkAdd(entryRows);
    await db.imports.add({
      ...params.importRecord,
      id: importId,
      scheduleId,
      createdAt: now,
    });
  });

  return scheduleId;
}

export async function upsertAssignment(
  input: Omit<Assignment, 'id' | 'createdAt' | 'updatedAt'> & { id?: string },
): Promise<Assignment> {
  const now = new Date().toISOString();
  const existing = input.id ? await db.assignments.get(input.id) : undefined;
  const row: Assignment = {
    ...input,
    id: input.id ?? newId(),
    title: input.title.trim(),
    createdAt: existing?.createdAt ?? now,
    updatedAt: now,
  };
  await db.assignments.put(row);
  return row;
}

export async function toggleAssignmentCompleted(id: string, isCompleted: boolean): Promise<void> {
  await db.assignments.update(id, { isCompleted, updatedAt: new Date().toISOString() });
}

export async function deleteAssignment(id: string): Promise<void> {
  await db.assignments.delete(id);
}

export async function upsertGrade(
  input: Omit<Grade, 'id' | 'createdAt' | 'updatedAt'> & { id?: string },
): Promise<Grade> {
  const now = new Date().toISOString();
  const existing = input.id ? await db.grades.get(input.id) : undefined;
  const row: Grade = {
    ...input,
    id: input.id ?? newId(),
    subjectTitle: input.subjectTitle.trim(),
    createdAt: existing?.createdAt ?? now,
    updatedAt: now,
  };
  await db.grades.put(row);
  return row;
}

export async function deleteGrade(id: string): Promise<void> {
  await db.grades.delete(id);
}

export async function insertStudySessionIdempotent(
  input: Omit<StudySession, 'completedAt'> & { completedAt?: string },
): Promise<void> {
  const row: StudySession = {
    ...input,
    completedAt: input.completedAt ?? new Date().toISOString(),
  };
  await db.transaction('rw', db.studySessions, async () => {
    const existing = await db.studySessions.get(row.id);
    if (!existing) {
      await db.studySessions.add(row);
    }
  });
}

export async function deleteStudySession(id: string): Promise<void> {
  await db.studySessions.delete(id);
}

async function enforceShiftPatternExclusiveActivation(
  patternId: string,
  now: string,
): Promise<void> {
  const allSchedules = await db.schedules.toArray();
  const linkedOjt = allSchedules.find((s) => s.ojtShiftPatternId === patternId);
  if (linkedOjt) {
    await enforceExclusiveScheduleActivation(linkedOjt.id, 'ojt', patternId, now);
    if (!linkedOjt.isActive) {
      await db.schedules.update(linkedOjt.id, { isActive: true, updatedAt: now });
    }
    return;
  }
  for (const s of allSchedules) {
    if (s.isActive && s.scheduleType === 'ojt') {
      await db.schedules.update(s.id, { isActive: false, updatedAt: now });
      if (s.ojtShiftPatternId && s.ojtShiftPatternId !== patternId) {
        await db.shiftPatterns.update(s.ojtShiftPatternId, { isActive: false, updatedAt: now });
      }
    }
  }
}

export async function upsertShiftPattern(
  input: Omit<ShiftPatternSchedule, 'id' | 'createdAt' | 'updatedAt'> & { id?: string },
): Promise<ShiftPatternSchedule> {
  const now = new Date().toISOString();
  const legendMap = new Map(input.legend.map((l) => [l.code, l]));
  const fixedWeekdayShifts: Record<string, string> = {};
  for (const d of input.fixedOffDays ?? []) {
    if (Number.isInteger(d) && d >= 1 && d <= 7) {
      const offDef = input.legend.find((l) => l.isOff);
      if (offDef) fixedWeekdayShifts[String(d)] = offDef.code;
    }
  }
  for (const [k, code] of Object.entries(input.fixedWeekdayShifts ?? {})) {
    const iso = Number.parseInt(k, 10);
    if (Number.isInteger(iso) && iso >= 1 && iso <= 7 && String(iso) === k && legendMap.has(code)) {
      fixedWeekdayShifts[k] = code;
    }
  }
  const fixedOffDays = Object.entries(fixedWeekdayShifts)
    .filter(([, code]) => legendMap.get(code)?.isOff)
    .map(([k]) => Number.parseInt(k, 10))
    .sort((a, b) => a - b);

  let row!: ShiftPatternSchedule;
  await db.transaction('rw', [db.schedules, db.shiftPatterns], async () => {
    const existing = input.id ? await db.shiftPatterns.get(input.id) : undefined;
    row = {
      ...input,
      fixedOffDays,
      fixedWeekdayShifts,
      id: input.id ?? newId(),
      title: input.title.trim(),
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    };
    if (row.isActive) {
      await enforceShiftPatternExclusiveActivation(row.id, now);
    }
    await db.shiftPatterns.put(row);
  });
  return row;
}

export async function toggleShiftPatternActive(id: string, isActive: boolean): Promise<void> {
  const now = new Date().toISOString();
  await db.transaction('rw', [db.schedules, db.shiftPatterns], async () => {
    const target = await db.shiftPatterns.get(id);
    if (!target) return;
    if (isActive) {
      await enforceShiftPatternExclusiveActivation(id, now);
    } else {
      const allSchedules = await db.schedules.toArray();
      const linkedOjt = allSchedules.find((s) => s.ojtShiftPatternId === id);
      if (linkedOjt?.isActive) {
        await db.schedules.update(linkedOjt.id, { isActive: false, updatedAt: now });
      }
    }
    await db.shiftPatterns.update(id, { isActive, updatedAt: now });
  });
}

export async function setShiftDayOverride(
  patternId: string,
  ymd: string,
  shiftCode: string | null,
): Promise<void> {
  await db.transaction('rw', db.shiftPatterns, async () => {
    const existing = await db.shiftPatterns.get(patternId);
    if (!existing) return;
    const nextOverrides = { ...existing.overrides };
    if (shiftCode === null) {
      delete nextOverrides[ymd];
    } else {
      nextOverrides[ymd] = shiftCode;
    }
    await db.shiftPatterns.update(patternId, {
      overrides: nextOverrides,
      updatedAt: new Date().toISOString(),
    });
  });
}

export async function logShiftAttendance(
  patternId: string,
  ymd: string,
  status: AttendanceStatus | null,
): Promise<void> {
  await db.transaction('rw', db.shiftPatterns, async () => {
    const existing = await db.shiftPatterns.get(patternId);
    if (!existing) return;
    const nextLogs = { ...(existing.attendanceLogs ?? {}) };
    if (status === null) {
      delete nextLogs[ymd];
    } else {
      nextLogs[ymd] = status;
    }
    await db.shiftPatterns.update(patternId, {
      attendanceLogs: nextLogs,
      updatedAt: new Date().toISOString(),
    });
  });
}

export async function deleteShiftPattern(id: string): Promise<void> {
  const now = new Date().toISOString();
  await db.transaction('rw', [db.shiftPatterns, db.schedules], async () => {
    const linkedSchedules = await db.schedules
      .filter((s) => s.ojtShiftPatternId === id)
      .toArray();
    for (const s of linkedSchedules) {
      await db.schedules.update(s.id, { ojtShiftPatternId: null, updatedAt: now });
    }
    await db.shiftPatterns.delete(id);
  });
}

export async function updatePreferences(
  patch: Partial<Omit<UserPreference, 'id'>>,
): Promise<UserPreference> {
  const current = await ensureDefaultPreferences();
  const updated: UserPreference = { ...current, ...patch, id: 1 };
  await db.userPreferences.put(updated);
  return updated;
}

export async function resetAllLocalData(): Promise<void> {
  await db.transaction(
    'rw',
    [
      db.schedules,
      db.scheduleEntries,
      db.imports,
      db.userPreferences,
      db.attendanceLogs,
      db.attendanceLogDuplicates,
      db.assignments,
      db.grades,
      db.studySessions,
      db.shiftPatterns,
    ],
    async () => {
      await Promise.all([
        db.schedules.clear(),
        db.scheduleEntries.clear(),
        db.imports.clear(),
        db.userPreferences.clear(),
        db.attendanceLogs.clear(),
        db.attendanceLogDuplicates.clear(),
        db.assignments.clear(),
        db.grades.clear(),
        db.studySessions.clear(),
        db.shiftPatterns.clear(),
      ]);
      await db.userPreferences.put(DEFAULT_USER_PREFERENCES);
    },
  );
  writeOperationalSettings(DEFAULT_OPERATIONAL_SETTINGS);
  try {
    localStorage.removeItem('isked_active_study_timer');
    localStorage.removeItem('isked_fired_reminders');
  } catch {
    // Ignore storage errors when blocked.
  }
}
