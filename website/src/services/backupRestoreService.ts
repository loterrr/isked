import { db, DEFAULT_USER_PREFERENCES } from '../data/db';
import { consolidateAttendanceRows } from '../data/repositories';
import {
  readOperationalSettings,
  writeOperationalSettings,
} from '../data/operationalSettings';
import { validateShiftPattern } from '../domain/shiftPatternEngine';
import type {
  Assignment,
  AttendanceLog,
  Grade,
  ImportRecord,
  OperationalSettings,
  Schedule,
  ScheduleEntry,
  ShiftPatternSchedule,
  StudySession,
  UserPreference,
} from '../types/models';

export const MAX_BACKUP_BYTES = 64 * 1024 * 1024;
// Version 1 crypto parameters (PBKDF2 10000, AES-256-CBC + HMAC-SHA256) must stay aligned with Flutter mobile; changing requires a coordinated v2 migration.
const PBKDF2_ITERATIONS = 10000;
const KEY_BITS = 256;

export class InvalidBackupPassphraseError extends Error {
  constructor(message = 'Incorrect password or corrupted backup file') {
    super(message);
    this.name = 'InvalidBackupPassphraseError';
  }
}

export class BackupValidationError extends Error {
  constructor(message: string) {
    super(message);
    this.name = 'BackupValidationError';
  }
}

export interface BackupSummary {
  exportedAt: string;
  schedulesCount: number;
  classesCount: number;
  assignmentsCount: number;
  gradesCount: number;
  studySessionsCount: number;
  attendanceLogsCount: number;
  shiftPatternsCount: number;
  appVersion: string;
}

interface ValidatedBackupData {
  schedules: Schedule[];
  scheduleEntries: ScheduleEntry[];
  imports: ImportRecord[];
  userPreferences: UserPreference[];
  attendanceLogs: AttendanceLog[];
  attendanceLogDuplicates: AttendanceLog[];
  assignments: Assignment[];
  grades: Grade[];
  studySessions: StudySession[];
  shiftPatterns: ShiftPatternSchedule[];
}

function getSubtle(): SubtleCrypto {
  if (!globalThis.crypto?.subtle) {
    throw new Error('Web Crypto API is unavailable in this environment.');
  }
  return globalThis.crypto.subtle;
}

function toArrayBuffer(bytes: Uint8Array): ArrayBuffer {
  const copy = new Uint8Array(bytes.byteLength);
  copy.set(bytes);
  return copy.buffer;
}

function bytesToBase64(bytes: Uint8Array): string {
  let binary = '';
  const chunkSize = 0x8000;
  for (let i = 0; i < bytes.length; i += chunkSize) {
    binary += String.fromCharCode(...bytes.subarray(i, i + chunkSize));
  }
  return btoa(binary);
}

function base64ToBytes(b64: string): Uint8Array {
  const binary = atob(b64);
  const out = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) {
    out[i] = binary.charCodeAt(i);
  }
  return out;
}

async function deriveKeyBytes(password: string, salt: Uint8Array): Promise<Uint8Array> {
  const subtle = getSubtle();
  const pwBytes = new TextEncoder().encode(password);
  const baseKey = await subtle.importKey('raw', toArrayBuffer(pwBytes), 'PBKDF2', false, [
    'deriveBits',
  ]);
  const bits = await subtle.deriveBits(
    {
      name: 'PBKDF2',
      salt: toArrayBuffer(salt),
      iterations: PBKDF2_ITERATIONS,
      hash: 'SHA-256',
    },
    baseKey,
    KEY_BITS,
  );
  return new Uint8Array(bits);
}

async function computeHmacSha256(keyBytes: Uint8Array, message: Uint8Array): Promise<Uint8Array> {
  const subtle = getSubtle();
  const hmacKey = await subtle.importKey(
    'raw',
    toArrayBuffer(keyBytes),
    { name: 'HMAC', hash: 'SHA-256' },
    false,
    ['sign'],
  );
  const sig = await subtle.sign('HMAC', hmacKey, toArrayBuffer(message));
  return new Uint8Array(sig);
}

function concatBytes(...arrays: Uint8Array[]): Uint8Array {
  const total = arrays.reduce((sum, arr) => sum + arr.length, 0);
  const merged = new Uint8Array(total);
  let offset = 0;
  for (const arr of arrays) {
    merged.set(arr, offset);
    offset += arr.length;
  }
  return merged;
}

export async function exportEncryptedBackup(password: string): Promise<{
  filename: string;
  content: string;
  blob: Blob;
}> {
  if (!password) {
    throw new BackupValidationError('Enter a backup password.');
  }

  const snapshot = await db.transaction(
    'r',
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
    async () => ({
      schedules: await db.schedules.toArray(),
      scheduleEntries: await db.scheduleEntries.toArray(),
      imports: await db.imports.toArray(),
      userPreferences: await db.userPreferences.toArray(),
      attendanceLogs: await db.attendanceLogs.toArray(),
      attendanceLogDuplicates: await db.attendanceLogDuplicates.toArray(),
      assignments: await db.assignments.toArray(),
      grades: await db.grades.toArray(),
      studySessions: await db.studySessions.toArray(),
      shiftPatterns: await db.shiftPatterns.toArray(),
    }),
  );

  const settings = readOperationalSettings();
  const payloadMap = {
    schemaVersion: 7,
    app: 'iSked',
    appVersion: '1.0.0+1',
    exportedAt: new Date().toISOString(),
    flags: { hasCompletedTour: settings.has_completed_onboarding },
    operationalSettings: {
      class_reminders_enabled: settings.class_reminders_enabled,
      reminder_lead_minutes: settings.reminder_lead_minutes,
      daily_digest_enabled: settings.daily_digest_enabled,
      auto_mute_enabled: settings.auto_mute_enabled,
      gpa_scale_type: settings.gpa_scale_type,
    },
    data: {
      attendanceLogDuplicates: snapshot.attendanceLogDuplicates,
      schedules: snapshot.schedules,
      scheduleEntries: snapshot.scheduleEntries,
      imports: snapshot.imports,
      userPreferences:
        snapshot.userPreferences.length > 0
          ? snapshot.userPreferences
          : [DEFAULT_USER_PREFERENCES],
      attendanceLogs: snapshot.attendanceLogs,
      assignments: snapshot.assignments,
      grades: snapshot.grades,
      studySessions: snapshot.studySessions,
      ...(snapshot.shiftPatterns.length > 0 ? { shiftPatterns: snapshot.shiftPatterns } : {}),
    },
  };

  const rawBytes = new TextEncoder().encode(JSON.stringify(payloadMap));
  const salt = globalThis.crypto.getRandomValues(new Uint8Array(16));
  const iv = globalThis.crypto.getRandomValues(new Uint8Array(16));
  const derivedKeyBytes = await deriveKeyBytes(password, salt);

  const subtle = getSubtle();
  const aesKey = await subtle.importKey('raw', toArrayBuffer(derivedKeyBytes), 'AES-CBC', false, [
    'encrypt',
  ]);
  const encryptedBuffer = await subtle.encrypt(
    { name: 'AES-CBC', iv: toArrayBuffer(iv) },
    aesKey,
    toArrayBuffer(rawBytes),
  );
  const cipherBytes = new Uint8Array(encryptedBuffer);
  const tagBytes = await computeHmacSha256(
    derivedKeyBytes,
    concatBytes(salt, iv, cipherBytes),
  );

  const container = {
    format: 'isked_encrypted_backup',
    version: 1,
    salt: bytesToBase64(salt),
    iv: bytesToBase64(iv),
    ciphertext: bytesToBase64(cipherBytes),
    tag: bytesToBase64(tagBytes),
  };

  const content = JSON.stringify(container);
  const stamp = new Date().toISOString().replace(/[:\-.]/g, '');
  const filename = `isked_backup_${stamp}.isked`;
  const blob = new Blob([content], { type: 'application/octet-stream' });

  return { filename, content, blob };
}

async function decryptBackupPayload(
  fileContent: string,
  password: string,
): Promise<Record<string, unknown>> {
  if (fileContent.length > MAX_BACKUP_BYTES) {
    throw new BackupValidationError('Backup is too large to restore safely (maximum 64 MB).');
  }

  let container: unknown;
  try {
    container = JSON.parse(fileContent);
  } catch {
    throw new InvalidBackupPassphraseError('File is not a valid iSked backup archive.');
  }

  if (!container || typeof container !== 'object' || Array.isArray(container)) {
    throw new InvalidBackupPassphraseError('Unsupported backup archive format.');
  }
  const rec = container as Record<string, unknown>;
  if (rec.format !== 'isked_encrypted_backup') {
    throw new InvalidBackupPassphraseError('Unsupported backup archive format.');
  }
  if (
    rec.version !== 1 ||
    typeof rec.salt !== 'string' ||
    typeof rec.iv !== 'string' ||
    typeof rec.ciphertext !== 'string' ||
    typeof rec.tag !== 'string'
  ) {
    throw new InvalidBackupPassphraseError('Unsupported or damaged backup archive.');
  }

  let salt: Uint8Array;
  let ivBytes: Uint8Array;
  let cipherBytes: Uint8Array;
  let tagBytes: Uint8Array;
  try {
    salt = base64ToBytes(rec.salt);
    ivBytes = base64ToBytes(rec.iv);
    cipherBytes = base64ToBytes(rec.ciphertext);
    tagBytes = base64ToBytes(rec.tag);
  } catch {
    throw new InvalidBackupPassphraseError('Backup archive is damaged.');
  }

  if (
    salt.length !== 16 ||
    ivBytes.length !== 16 ||
    tagBytes.length !== 32 ||
    cipherBytes.length === 0 ||
    cipherBytes.length % 16 !== 0
  ) {
    throw new InvalidBackupPassphraseError('Backup archive is damaged.');
  }

  const derivedKeyBytes = await deriveKeyBytes(password, salt);
  const expectedTag = await computeHmacSha256(
    derivedKeyBytes,
    concatBytes(salt, ivBytes, cipherBytes),
  );

  let diff = expectedTag.length ^ tagBytes.length;
  for (let i = 0; i < tagBytes.length; i++) {
    diff |= expectedTag[i] ^ tagBytes[i];
  }
  if (diff !== 0) {
    throw new InvalidBackupPassphraseError('Incorrect password or corrupted backup file.');
  }

  try {
    const subtle = getSubtle();
    const aesKey = await subtle.importKey('raw', toArrayBuffer(derivedKeyBytes), 'AES-CBC', false, [
      'decrypt',
    ]);
    const decryptedBuffer = await subtle.decrypt(
      { name: 'AES-CBC', iv: toArrayBuffer(ivBytes) },
      aesKey,
      toArrayBuffer(cipherBytes),
    );
    const jsonStr = new TextDecoder().decode(decryptedBuffer);
    const parsed = JSON.parse(jsonStr);
    if (!parsed || typeof parsed !== 'object' || Array.isArray(parsed)) {
      throw new Error('Invalid root payload');
    }
    return parsed as Record<string, unknown>;
  } catch {
    throw new InvalidBackupPassphraseError('Decryption failed. Please check your password.');
  }
}

function failInvalid(field: string): never {
  throw new BackupValidationError(
    `Backup contains invalid ${field}. Existing data has not been changed.`,
  );
}

function isValidIsoDate(value: unknown): boolean {
  return typeof value === 'string' && !Number.isNaN(Date.parse(value));
}

export function validateBackupPayload(payload: Record<string, unknown>): ValidatedBackupData {
  const version = payload.schemaVersion;
  if (typeof version !== 'number' || !Number.isInteger(version) || version < 1 || version > 7) {
    throw new BackupValidationError(
      'Unsupported backup version. Update iSked or choose another backup.',
    );
  }
  if (payload.app !== 'iSked') failInvalid('app metadata');
  const rawData = payload.data;
  if (!rawData || typeof rawData !== 'object' || Array.isArray(rawData)) {
    failInvalid('data');
  }

  const data = { ...(rawData as Record<string, unknown>) };
  const coreTables = [
    'schedules',
    'scheduleEntries',
    'imports',
    'userPreferences',
    'attendanceLogs',
    'attendanceLogDuplicates',
    'assignments',
    'grades',
    'studySessions',
  ] as const;

  const ids: Record<string, Set<string>> = {};

  for (const table of coreTables) {
    if (!(table in data)) {
      const optionalRecovery = table === 'attendanceLogDuplicates' && version < 6;
      if (!optionalRecovery && (table === 'schedules' || table === 'scheduleEntries' || version >= 5)) {
        failInvalid(table);
      }
      data[table] = [];
    }

    const rows = data[table];
    if (!Array.isArray(rows)) failInvalid(table);
    ids[table] = new Set<string>();

    for (const row of rows) {
      if (!row || typeof row !== 'object' || Array.isArray(row)) failInvalid(`${table} row`);
      const rec = row as Record<string, unknown>;
      const id = rec.id;
      if (table === 'userPreferences') {
        if (typeof id !== 'number' || !Number.isInteger(id)) failInvalid(`${table} ID`);
      } else {
        if (typeof id !== 'string' || !id || ids[table].has(id)) {
          failInvalid(`${table} ID`);
        }
        ids[table].add(id);
      }

      for (const dateField of [
        'createdAt',
        'updatedAt',
        'completedAt',
        'startDate',
        'endDate',
        'dueDate',
      ]) {
        const val = rec[dateField];
        if (val !== undefined && val !== null && !isValidIsoDate(val)) {
          failInvalid(`${table} ${dateField}`);
        }
      }
    }
  }

  const validateFields = (
    table: string,
    requiredStrings: string[],
    optionalStrings: string[],
    booleans: string[],
  ) => {
    for (const row of data[table] as Array<Record<string, unknown>>) {
      for (const field of requiredStrings) {
        const v = row[field];
        if (typeof v !== 'string' || !v.trim()) failInvalid(`${table} ${field}`);
      }
      for (const field of optionalStrings) {
        const v = row[field];
        if (v !== undefined && v !== null && typeof v !== 'string') {
          failInvalid(`${table} ${field}`);
        }
      }
      for (const field of booleans) {
        const v = row[field];
        if (v !== undefined && v !== null && typeof v !== 'boolean') {
          failInvalid(`${table} ${field}`);
        }
      }
    }
  };

  validateFields(
    'schedules',
    ['title'],
    [
      'description',
      'academicYear',
      'term',
      'scheduleType',
      'ojtCompany',
      'ojtRole',
      'ojtSupervisor',
      'ojtDutyMode',
      'ojtShiftPatternId',
    ],
    ['isActive'],
  );
  for (const row of data.schedules as Array<Record<string, unknown>>) {
    if (
      row.scheduleType !== undefined &&
      row.scheduleType !== null &&
      row.scheduleType !== 'class' &&
      row.scheduleType !== 'ojt'
    ) {
      failInvalid('schedules scheduleType');
    }
    if (
      row.ojtDutyMode !== undefined &&
      row.ojtDutyMode !== null &&
      row.ojtDutyMode !== 'fixed' &&
      row.ojtDutyMode !== 'rotating'
    ) {
      failInvalid('schedules ojtDutyMode');
    }
    for (const numField of ['ojtRequiredMinutes', 'ojtCompletedOffsetMinutes', 'ojtBreakMinutes']) {
      const val = row[numField];
      if (val !== undefined && val !== null && (typeof val !== 'number' || !Number.isFinite(val) || val < 0)) {
        failInvalid(`schedules ${numField}`);
      }
    }
  }
  validateFields(
    'scheduleEntries',
    ['title', 'startTime', 'endTime', 'scheduleId'],
    ['description', 'location', 'instructor', 'category', 'recurrenceRule'],
    ['isAllDay'],
  );
  validateFields('imports', ['fileName', 'sourceType'], ['rawText', 'processingStatus'], []);
  validateFields('attendanceLogs', ['entryId', 'date', 'status'], ['notes'], []);
  validateFields('attendanceLogDuplicates', ['entryId', 'date', 'status'], ['notes'], []);
  validateFields('assignments', ['title', 'dueDate'], ['subjectTitle', 'type'], ['isCompleted']);
  validateFields('grades', ['subjectTitle'], ['courseCode', 'term'], ['isPassed']);
  validateFields('studySessions', ['subjectTitle'], ['courseCode', 'sessionType', 'notes'], []);
  validateFields(
    'userPreferences',
    [],
    ['themeMode', 'timeFormat', 'defaultScheduleView'],
    [
      'weekStartsMonday',
      'notify30Min',
      'notify15Min',
      'notify10Min',
      'notify5Min',
      'notifyAtStart',
    ],
  );

  if ((data.userPreferences as unknown[]).length > 1) failInvalid('preferences');

  const checkRef = (table: string, field: string, target: string, required = false) => {
    for (const row of data[table] as Array<Record<string, unknown>>) {
      const value = row[field];
      if ((value === undefined || value === null) && !required) continue;
      if (typeof value !== 'string' || !ids[target].has(value)) {
        failInvalid(`${table} ${field} reference`);
      }
    }
  };

  checkRef('scheduleEntries', 'scheduleId', 'schedules', true);
  checkRef('imports', 'scheduleId', 'schedules', false);
  checkRef('assignments', 'scheduleId', 'schedules', false);
  checkRef('grades', 'scheduleId', 'schedules', false);
  checkRef('attendanceLogs', 'entryId', 'scheduleEntries', true);
  checkRef('attendanceLogDuplicates', 'entryId', 'scheduleEntries', true);
  checkRef('studySessions', 'scheduleEntryId', 'scheduleEntries', false);

  for (const table of ['attendanceLogs', 'attendanceLogDuplicates'] as const) {
    for (const row of data[table] as Array<Record<string, unknown>>) {
      if (!/^\d{4}-\d{2}-\d{2}$/.test(row.date as string)) {
        failInvalid(`${table} date`);
      }
      if (row.status !== 'attended' && row.status !== 'absent' && row.status !== 'cancelled') {
        failInvalid(`${table} status`);
      }
    }
  }

  for (const row of data.scheduleEntries as Array<Record<string, unknown>>) {
    const day = row.dayOfWeek;
    if (typeof day !== 'number' || !Number.isInteger(day) || day < 1 || day > 7) {
      failInvalid('class day');
    }
    if (row.color !== undefined && row.color !== null && typeof row.color !== 'number') {
      failInvalid('class color');
    }
    for (const field of ['startTime', 'endTime']) {
      if (!/^(?:[01]\d|2[0-3]):[0-5]\d$/.test(row[field] as string)) {
        failInvalid('class time');
      }
    }
  }

  for (const row of data.grades as Array<Record<string, unknown>>) {
    const grade = row.grade;
    const units = row.units;
    if (typeof grade !== 'number' || !Number.isFinite(grade) || grade < 0 || grade > 100) {
      failInvalid('grade');
    }
    if (
      units !== undefined &&
      units !== null &&
      (typeof units !== 'number' || !Number.isFinite(units) || units <= 0)
    ) {
      failInvalid('grade units');
    }
  }

  const validImportSources = new Set(['camera', 'image', 'pdf', 'xlsx', 'csv', 'manual', 'text']);
  for (const row of data.imports as Array<Record<string, unknown>>) {
    if (!validImportSources.has(row.sourceType as string)) {
      failInvalid('imports sourceType');
    }
    const confidence = row.confidence;
    if (
      confidence !== undefined &&
      confidence !== null &&
      (typeof confidence !== 'number' || !Number.isFinite(confidence))
    ) {
      failInvalid('import confidence');
    }
  }

  const validAssignmentTypes = new Set(['assignment', 'exam', 'quiz', 'project']);
  for (const row of data.assignments as Array<Record<string, unknown>>) {
    if (row.type !== undefined && row.type !== null && !validAssignmentTypes.has(row.type as string)) {
      failInvalid('assignments type');
    }
  }

  for (const row of data.userPreferences as Array<Record<string, unknown>>) {
    if (
      row.themeMode !== undefined &&
      row.themeMode !== null &&
      row.themeMode !== 'light' &&
      row.themeMode !== 'dark' &&
      row.themeMode !== 'system'
    ) {
      failInvalid('userPreferences themeMode');
    }
    if (
      row.timeFormat !== undefined &&
      row.timeFormat !== null &&
      row.timeFormat !== '12h' &&
      row.timeFormat !== '24h'
    ) {
      failInvalid('userPreferences timeFormat');
    }
    if (
      row.defaultScheduleView !== undefined &&
      row.defaultScheduleView !== null &&
      row.defaultScheduleView !== 'day' &&
      row.defaultScheduleView !== 'week'
    ) {
      failInvalid('userPreferences defaultScheduleView');
    }
  }

  for (const row of data.studySessions as Array<Record<string, unknown>>) {
    const mins = row.durationMinutes;
    if (typeof mins !== 'number' || !Number.isInteger(mins) || mins < 0) {
      failInvalid('study duration');
    }
  }

  if (!isValidIsoDate(payload.exportedAt)) failInvalid('export date');
  if (payload.appVersion !== undefined && payload.appVersion !== null && typeof payload.appVersion !== 'string') {
    failInvalid('app version');
  }
  if (
    payload.operationalSettings !== undefined &&
    payload.operationalSettings !== null &&
    (typeof payload.operationalSettings !== 'object' || Array.isArray(payload.operationalSettings))
  ) {
    failInvalid('settings');
  }
  if (
    payload.flags !== undefined &&
    payload.flags !== null &&
    (typeof payload.flags !== 'object' || Array.isArray(payload.flags))
  ) {
    failInvalid('flags');
  }

  const rawShifts = data.shiftPatterns ?? [];
  if (!Array.isArray(rawShifts)) failInvalid('shiftPatterns');
  const shiftIds = new Set<string>();
  const shiftPatterns: ShiftPatternSchedule[] = [];
  for (const item of rawShifts) {
    if (!item || typeof item !== 'object' || Array.isArray(item)) failInvalid('shiftPatterns row');
    const s = item as ShiftPatternSchedule;
    if (typeof s.id !== 'string' || !s.id || shiftIds.has(s.id)) failInvalid('shiftPatterns ID');
    shiftIds.add(s.id);
    if (validateShiftPattern(s) !== null) failInvalid('shiftPatterns schedule');
    const legendMap = new Map(s.legend.map((l) => [l.code, l]));
    const fixedWeekdayShifts: Record<string, string> = {};
    if (Array.isArray(s.fixedOffDays)) {
      const offCode = s.legend.find((l) => l.isOff)?.code;
      if (offCode) {
        for (const d of s.fixedOffDays) {
          if (Number.isInteger(d) && d >= 1 && d <= 7) fixedWeekdayShifts[String(d)] = offCode;
        }
      }
    }
    if (s.fixedWeekdayShifts && typeof s.fixedWeekdayShifts === 'object' && !Array.isArray(s.fixedWeekdayShifts)) {
      for (const [k, code] of Object.entries(s.fixedWeekdayShifts)) {
        const iso = Number.parseInt(k, 10);
        if (Number.isInteger(iso) && iso >= 1 && iso <= 7 && String(iso) === k && legendMap.has(code)) {
          fixedWeekdayShifts[k] = code;
        }
      }
    }
    const fixedOffDays = Object.entries(fixedWeekdayShifts)
      .filter(([, code]) => legendMap.get(code)?.isOff)
      .map(([k]) => Number.parseInt(k, 10))
      .sort((a, b) => a - b);
    const attendanceLogs: Record<string, 'attended' | 'absent' | 'cancelled'> = {};
    if (s.attendanceLogs !== undefined && s.attendanceLogs !== null) {
      if (typeof s.attendanceLogs !== 'object' || Array.isArray(s.attendanceLogs)) {
        failInvalid('shiftPatterns attendanceLogs');
      }
      for (const [ymd, status] of Object.entries(s.attendanceLogs)) {
        if (
          !/^\d{4}-\d{2}-\d{2}$/.test(ymd) ||
          (status !== 'attended' && status !== 'absent' && status !== 'cancelled')
        ) {
          failInvalid('shiftPatterns attendanceLogs');
        }
        attendanceLogs[ymd] = status;
      }
    }
    shiftPatterns.push({
      ...s,
      fixedOffDays,
      fixedWeekdayShifts,
      ...(Object.keys(attendanceLogs).length > 0 ? { attendanceLogs } : {}),
    });
  }

  for (const row of data.schedules as Array<Record<string, unknown>>) {
    const pid = row.ojtShiftPatternId;
    if (pid !== undefined && pid !== null && (typeof pid !== 'string' || !shiftIds.has(pid))) {
      failInvalid('schedules ojtShiftPatternId reference');
    }
  }

  const nowIso = new Date().toISOString();
  return {
    schedules: (data.schedules as Array<Record<string, unknown>>).map((s) => ({
      id: s.id as string,
      title: s.title as string,
      description: (s.description as string | null) ?? null,
      academicYear: (s.academicYear as string | null) ?? null,
      term: (s.term as string | null) ?? null,
      startDate: (s.startDate as string | null) ?? null,
      endDate: (s.endDate as string | null) ?? null,
      isActive: (s.isActive as boolean | undefined) ?? true,
      scheduleType: (s.scheduleType as 'class' | 'ojt' | undefined) ?? 'class',
      ojtCompany: (s.ojtCompany as string | null) ?? null,
      ojtRole: (s.ojtRole as string | null) ?? null,
      ojtSupervisor: (s.ojtSupervisor as string | null) ?? null,
      ojtRequiredMinutes: (s.ojtRequiredMinutes as number | null) ?? null,
      ojtCompletedOffsetMinutes: (s.ojtCompletedOffsetMinutes as number | null) ?? null,
      ojtBreakMinutes: (s.ojtBreakMinutes as number | null) ?? null,
      ojtDutyMode: (s.ojtDutyMode as 'fixed' | 'rotating' | null) ?? null,
      ojtShiftPatternId: (s.ojtShiftPatternId as string | null) ?? null,
      createdAt: (s.createdAt as string | undefined) ?? nowIso,
      updatedAt: (s.updatedAt as string | undefined) ?? nowIso,
    })),
    scheduleEntries: (data.scheduleEntries as Array<Record<string, unknown>>).map((e) => ({
      id: e.id as string,
      scheduleId: e.scheduleId as string,
      title: e.title as string,
      description: (e.description as string | null) ?? null,
      dayOfWeek: e.dayOfWeek as number,
      startTime: e.startTime as string,
      endTime: e.endTime as string,
      location: (e.location as string | null) ?? null,
      instructor: (e.instructor as string | null) ?? null,
      category: (e.category as string | undefined) ?? 'class',
      color: (e.color as number | undefined) ?? 0xff2947c7,
      recurrenceRule: (e.recurrenceRule as string | null) ?? null,
      isAllDay: (e.isAllDay as boolean | undefined) ?? false,
      createdAt: (e.createdAt as string | undefined) ?? nowIso,
      updatedAt: (e.updatedAt as string | undefined) ?? nowIso,
    })),
    imports: (data.imports as Array<Record<string, unknown>>).map((i) => ({
      id: i.id as string,
      scheduleId: (i.scheduleId as string | null) ?? null,
      fileName: i.fileName as string,
      sourceType: i.sourceType as ImportRecord['sourceType'],
      processingStatus: (i.processingStatus as string | undefined) ?? 'completed',
      rawText: (i.rawText as string | null) ?? null,
      confidence: (i.confidence as number | null) ?? null,
      createdAt: (i.createdAt as string | undefined) ?? nowIso,
    })),
    userPreferences: (data.userPreferences as Array<Record<string, unknown>>).map((p) => ({
      id: 1,
      themeMode: (p.themeMode as UserPreference['themeMode'] | undefined) ?? 'system',
      timeFormat: (p.timeFormat as UserPreference['timeFormat'] | undefined) ?? '12h',
      weekStartsMonday: (p.weekStartsMonday as boolean | undefined) ?? true,
      defaultScheduleView:
        (p.defaultScheduleView as UserPreference['defaultScheduleView'] | undefined) ?? 'week',
      notify30Min: (p.notify30Min as boolean | undefined) ?? true,
      notify15Min: (p.notify15Min as boolean | undefined) ?? false,
      notify10Min: (p.notify10Min as boolean | undefined) ?? true,
      notify5Min: (p.notify5Min as boolean | undefined) ?? false,
      notifyAtStart: (p.notifyAtStart as boolean | undefined) ?? false,
    })),
    attendanceLogs: (data.attendanceLogs as Array<Record<string, unknown>>).map((a) => ({
      id: a.id as string,
      entryId: a.entryId as string,
      date: a.date as string,
      status: a.status as AttendanceLog['status'],
      notes: (a.notes as string | null) ?? null,
      createdAt: (a.createdAt as string | undefined) ?? nowIso,
    })),
    attendanceLogDuplicates: (data.attendanceLogDuplicates as Array<Record<string, unknown>>).map(
      (a) => ({
        id: a.id as string,
        entryId: a.entryId as string,
        date: a.date as string,
        status: a.status as AttendanceLog['status'],
        notes: (a.notes as string | null) ?? null,
        createdAt: (a.createdAt as string | undefined) ?? nowIso,
      }),
    ),
    assignments: (data.assignments as Array<Record<string, unknown>>).map((a) => ({
      id: a.id as string,
      title: a.title as string,
      subjectTitle: (a.subjectTitle as string | null) ?? null,
      dueDate: a.dueDate as string,
      type: (a.type as Assignment['type'] | undefined) ?? 'assignment',
      isCompleted: (a.isCompleted as boolean | undefined) ?? false,
      scheduleId: (a.scheduleId as string | null) ?? null,
      createdAt: (a.createdAt as string | undefined) ?? nowIso,
      updatedAt: (a.updatedAt as string | undefined) ?? nowIso,
    })),
    grades: (data.grades as Array<Record<string, unknown>>).map((g) => ({
      id: g.id as string,
      scheduleId: (g.scheduleId as string | null) ?? null,
      subjectTitle: g.subjectTitle as string,
      courseCode: (g.courseCode as string | null) ?? null,
      grade: g.grade as number,
      units: (g.units as number | undefined) ?? 3,
      term: (g.term as string | null) ?? null,
      isPassed: (g.isPassed as boolean | undefined) ?? true,
      createdAt: (g.createdAt as string | undefined) ?? nowIso,
      updatedAt: (g.updatedAt as string | undefined) ?? nowIso,
    })),
    studySessions: (data.studySessions as Array<Record<string, unknown>>).map((s) => ({
      id: s.id as string,
      subjectTitle: s.subjectTitle as string,
      courseCode: (s.courseCode as string | null) ?? null,
      scheduleEntryId: (s.scheduleEntryId as string | null) ?? null,
      durationMinutes: s.durationMinutes as number,
      sessionType: (s.sessionType as string | undefined) ?? 'pomodoro',
      notes: (s.notes as string | null) ?? null,
      completedAt: (s.completedAt as string | undefined) ?? nowIso,
    })),
    shiftPatterns,
  };
}

export async function inspectBackupContent(
  fileContent: string,
  password: string,
): Promise<BackupSummary> {
  const payload = await decryptBackupPayload(fileContent, password);
  const data = validateBackupPayload(payload);
  return {
    exportedAt: payload.exportedAt as string,
    schedulesCount: data.schedules.length,
    classesCount: data.scheduleEntries.length,
    assignmentsCount: data.assignments.length,
    gradesCount: data.grades.length,
    studySessionsCount: data.studySessions.length,
    attendanceLogsCount: data.attendanceLogs.length,
    shiftPatternsCount: data.shiftPatterns.length,
    appVersion: (payload.appVersion as string | undefined) ?? '1.0.0+1',
  };
}

export async function restoreFromBackupContent(
  fileContent: string,
  password: string,
  guards?: { beginRestore?: () => void; endRestore?: () => void },
): Promise<BackupSummary> {
  guards?.beginRestore?.();
  try {
    const payload = await decryptBackupPayload(fileContent, password);
    const data = validateBackupPayload(payload);

    const settingsObj = (payload.operationalSettings as Record<string, unknown> | undefined) ?? {};
    const nextSettings: Partial<OperationalSettings> = {};
    if ('class_reminders_enabled' in settingsObj) {
      if (typeof settingsObj.class_reminders_enabled !== 'boolean') {
        throw new BackupValidationError('Invalid backed-up setting: class_reminders_enabled');
      }
      nextSettings.class_reminders_enabled = settingsObj.class_reminders_enabled;
    }
    if ('daily_digest_enabled' in settingsObj) {
      if (typeof settingsObj.daily_digest_enabled !== 'boolean') {
        throw new BackupValidationError('Invalid backed-up setting: daily_digest_enabled');
      }
      nextSettings.daily_digest_enabled = settingsObj.daily_digest_enabled;
    }
    if ('auto_mute_enabled' in settingsObj) {
      if (typeof settingsObj.auto_mute_enabled !== 'boolean') {
        throw new BackupValidationError('Invalid backed-up setting: auto_mute_enabled');
      }
      nextSettings.auto_mute_enabled = settingsObj.auto_mute_enabled;
    }
    if ('reminder_lead_minutes' in settingsObj) {
      const lead = settingsObj.reminder_lead_minutes;
      if (typeof lead !== 'number' || ![5, 10, 15, 30, 60].includes(lead)) {
        throw new BackupValidationError('Invalid backed-up setting: reminder_lead_minutes');
      }
      nextSettings.reminder_lead_minutes = lead as OperationalSettings['reminder_lead_minutes'];
    }
    if ('gpa_scale_type' in settingsObj) {
      const scale = settingsObj.gpa_scale_type;
      if (scale !== 'philippine' && scale !== 'us' && scale !== 'percentage') {
        throw new BackupValidationError('Invalid backed-up setting: gpa_scale_type');
      }
      nextSettings.gpa_scale_type = scale;
    }
    const tourFlag = (payload.flags as Record<string, unknown> | undefined)?.hasCompletedTour;
    if (tourFlag !== undefined && tourFlag !== null) {
      if (typeof tourFlag !== 'boolean') {
        throw new BackupValidationError('Invalid tour completion flag');
      }
      nextSettings.has_completed_onboarding = tourFlag;
    }

    const previousSettings = readOperationalSettings();
    const consolidated = consolidateAttendanceRows(data.attendanceLogs);
    const archivedDupes = [...data.attendanceLogDuplicates, ...consolidated.duplicates];

    try {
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
            db.attendanceLogs.clear(),
            db.attendanceLogDuplicates.clear(),
            db.studySessions.clear(),
            db.grades.clear(),
            db.assignments.clear(),
            db.scheduleEntries.clear(),
            db.imports.clear(),
            db.schedules.clear(),
            db.userPreferences.clear(),
            db.shiftPatterns.clear(),
          ]);

          await db.userPreferences.put(
            data.userPreferences.length > 0 ? data.userPreferences[0] : DEFAULT_USER_PREFERENCES,
          );
          if (data.schedules.length > 0) await db.schedules.bulkAdd(data.schedules);
          if (data.imports.length > 0) await db.imports.bulkAdd(data.imports);
          if (data.scheduleEntries.length > 0) await db.scheduleEntries.bulkAdd(data.scheduleEntries);
          if (consolidated.active.length > 0) await db.attendanceLogs.bulkAdd(consolidated.active);
          if (archivedDupes.length > 0) {
            await db.attendanceLogDuplicates.bulkAdd(archivedDupes);
          }
          if (data.assignments.length > 0) await db.assignments.bulkAdd(data.assignments);
          if (data.grades.length > 0) await db.grades.bulkAdd(data.grades);
          if (data.studySessions.length > 0) await db.studySessions.bulkAdd(data.studySessions);
          if (data.shiftPatterns.length > 0) await db.shiftPatterns.bulkAdd(data.shiftPatterns);
        },
      );
      writeOperationalSettings(nextSettings);
    } catch (error) {
      writeOperationalSettings(previousSettings);
      throw error;
    }

    return {
      exportedAt: payload.exportedAt as string,
      schedulesCount: data.schedules.length,
      classesCount: data.scheduleEntries.length,
      assignmentsCount: data.assignments.length,
      gradesCount: data.grades.length,
      studySessionsCount: data.studySessions.length,
      attendanceLogsCount: consolidated.active.length,
      shiftPatternsCount: data.shiftPatterns.length,
      appVersion: (payload.appVersion as string | undefined) ?? '1.0.0+1',
    };
  } finally {
    guards?.endRestore?.();
  }
}
