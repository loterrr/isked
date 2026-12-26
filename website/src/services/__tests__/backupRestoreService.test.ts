import nodeCrypto from 'node:crypto';
import { db } from '../../data/db';
import {
  createSchedule,
  resetAllLocalData,
  upsertEntry,
  upsertGrade,
  upsertShiftPattern,
} from '../../data/repositories';
import { SHIFT_PATTERN_PRESETS } from '../../domain/shiftPatternEngine';
import {
  BackupValidationError,
  InvalidBackupPassphraseError,
  MAX_BACKUP_BYTES,
  exportEncryptedBackup,
  inspectBackupContent,
  restoreFromBackupContent,
  validateBackupPayload,
} from '../backupRestoreService';

function concatBytes(...arrays: Uint8Array[]): Uint8Array {
  const total = arrays.reduce((sum, a) => sum + a.length, 0);
  const out = new Uint8Array(total);
  let offset = 0;
  for (const a of arrays) {
    out.set(a, offset);
    offset += a.length;
  }
  return out;
}

function toBase64(bytes: Uint8Array): string {
  let binary = '';
  for (let i = 0; i < bytes.length; i++) binary += String.fromCharCode(bytes[i]);
  return btoa(binary);
}

function fromBase64(b64: string): Uint8Array {
  const binary = atob(b64);
  const out = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) out[i] = binary.charCodeAt(i);
  return out;
}

function encryptUsingMobileWireFormat(payload: unknown, password: string): string {
  const salt = nodeCrypto.randomBytes(16);
  const iv = nodeCrypto.randomBytes(16);
  const key = nodeCrypto.pbkdf2Sync(password, salt, 10000, 32, 'sha256');
  const cipher = nodeCrypto.createCipheriv('aes-256-cbc', key, iv);
  const cipherBytes = concatBytes(
    cipher.update(JSON.stringify(payload), 'utf8'),
    cipher.final(),
  );
  const tag = nodeCrypto
    .createHmac('sha256', key)
    .update(concatBytes(salt, iv, cipherBytes))
    .digest();

  return JSON.stringify({
    format: 'isked_encrypted_backup',
    version: 1,
    salt: toBase64(salt),
    iv: toBase64(iv),
    ciphertext: toBase64(cipherBytes),
    tag: toBase64(tag),
  });
}

describe('backupRestoreService (.isked v1-v7 crypto parity)', () => {
  beforeEach(async () => {
    localStorage.clear();
    await resetAllLocalData();
  });

  it('round-trips schedules, entries, grades, shiftPatterns, and operational settings', async () => {
    const sched = await createSchedule({ title: 'Fall 2026' });
    await upsertEntry({
      scheduleId: sched.id,
      title: 'Databases',
      description: null,
      dayOfWeek: 1,
      startTime: '09:00',
      endTime: '10:30',
      location: 'Room 101',
      instructor: 'Prof. Lee',
      category: 'lecture',
      color: 0xffff5a36,
      recurrenceRule: null,
      isAllDay: false,
    });
    await upsertGrade({
      scheduleId: sched.id,
      subjectTitle: 'Databases',
      courseCode: 'CS 204',
      grade: 1.25,
      units: 3,
      term: '1st Sem 2026',
      isPassed: true,
    });
    await upsertShiftPattern({
      ...SHIFT_PATTERN_PRESETS.eightDayRotation,
      startDate: '2026-09-13',
      endDate: '2027-02-25',
      fixedOffDays: [3],
      fixedWeekdayShifts: { '1': 'D', '3': 'X' },
      overrides: { '2026-09-15': 'X' },
      isActive: true,
    });

    const exported = await exportEncryptedBackup('strong-pass-123');
    const summary = await inspectBackupContent(exported.content, 'strong-pass-123');
    expect(summary.schedulesCount).toBe(1);
    expect(summary.classesCount).toBe(1);
    expect(summary.gradesCount).toBe(1);
    expect(summary.shiftPatternsCount).toBe(1);

    // Decrypt using Node crypto directly to prove byte parity with mobile Flutter implementation.
    const parsedContainer = JSON.parse(exported.content);
    const salt = fromBase64(parsedContainer.salt);
    const iv = fromBase64(parsedContainer.iv);
    const cipherBytes = fromBase64(parsedContainer.ciphertext);
    const tag = fromBase64(parsedContainer.tag);
    const key = nodeCrypto.pbkdf2Sync('strong-pass-123', salt, 10000, 32, 'sha256');
    const expectedTag = nodeCrypto
      .createHmac('sha256', key)
      .update(concatBytes(salt, iv, cipherBytes))
      .digest();
    expect(toBase64(tag)).toBe(toBase64(expectedTag));

    const decipher = nodeCrypto.createDecipheriv('aes-256-cbc', key, iv);
    const decryptedJson = new TextDecoder().decode(
      concatBytes(decipher.update(cipherBytes), decipher.final()),
    );
    expect(JSON.parse(decryptedJson).schemaVersion).toBe(7);

    await resetAllLocalData();
    await restoreFromBackupContent(exported.content, 'strong-pass-123');
    expect(await db.schedules.count()).toBe(1);
    expect(await db.scheduleEntries.count()).toBe(1);
    const restoredShift = (await db.shiftPatterns.toArray())[0];
    expect(restoredShift.overrides['2026-09-15']).toBe('X');
    expect(restoredShift.fixedOffDays).toEqual([3]);
    expect(restoredShift.fixedWeekdayShifts).toEqual({ '1': 'D', '3': 'X' });
  });

  it('decrypts mobile v5 backup and archives duplicate attendance rows', async () => {
    const mobileV5Payload = {
      schemaVersion: 5,
      app: 'iSked',
      appVersion: '1.0.0+1',
      exportedAt: '2026-10-05T10:00:00.000Z',
      data: {
        schedules: [
          {
            id: 's1',
            title: 'Mobile Schedule',
            isActive: true,
            createdAt: '2026-10-01T00:00:00.000Z',
            updatedAt: '2026-10-01T00:00:00.000Z',
          },
        ],
        scheduleEntries: [
          {
            id: 'e1',
            scheduleId: 's1',
            title: 'Calculus',
            dayOfWeek: 1,
            startTime: '08:00',
            endTime: '09:30',
          },
        ],
        imports: [],
        userPreferences: [{ id: 1, themeMode: 'light', timeFormat: '24h' }],
        attendanceLogs: [
          {
            id: 'a-old',
            entryId: 'e1',
            date: '2026-10-05',
            status: 'absent',
            createdAt: '2026-10-05T07:00:00.000Z',
          },
          {
            id: 'a-new',
            entryId: 'e1',
            date: '2026-10-05',
            status: 'attended',
            createdAt: '2026-10-05T09:00:00.000Z',
          },
        ],
        assignments: [],
        grades: [],
        studySessions: [],
      },
    };

    const encrypted = encryptUsingMobileWireFormat(mobileV5Payload, 'mobile-pw');
    const summary = await restoreFromBackupContent(encrypted, 'mobile-pw');
    expect(summary.attendanceLogsCount).toBe(1);
    expect((await db.attendanceLogs.toArray())[0].id).toBe('a-new');
    expect((await db.attendanceLogDuplicates.toArray())[0].id).toBe('a-old');
  });

  it('round-trips OJT schedules and shiftPattern attendanceLogs in schemaVersion 7', async () => {
    const sp = await upsertShiftPattern({
      ...SHIFT_PATTERN_PRESETS.fourOnFourOff,
      startDate: '2026-09-01',
      endDate: '2026-12-15',
      overrides: {},
      attendanceLogs: { '2026-09-02': 'attended', '2026-09-03': 'absent' },
      isActive: true,
    });
    const ojt = await createSchedule({
      title: 'Plant Internship',
      scheduleType: 'ojt',
      ojtCompany: 'GridTech Corp',
      ojtRole: 'ECE Intern',
      ojtSupervisor: 'Engr. Dela Cruz',
      ojtRequiredMinutes: 486 * 60,
      ojtCompletedOffsetMinutes: 1200,
      ojtBreakMinutes: 60,
      ojtDutyMode: 'rotating',
      ojtShiftPatternId: sp.id,
      isActive: true,
    });

    const exported = await exportEncryptedBackup('ojt-pass-7');
    await resetAllLocalData();
    await restoreFromBackupContent(exported.content, 'ojt-pass-7');

    const restoredSched = await db.schedules.get(ojt.id);
    expect(restoredSched?.scheduleType).toBe('ojt');
    expect(restoredSched?.ojtCompany).toBe('GridTech Corp');
    expect(restoredSched?.ojtRequiredMinutes).toBe(486 * 60);
    expect(restoredSched?.ojtCompletedOffsetMinutes).toBe(1200);
    expect(restoredSched?.ojtBreakMinutes).toBe(60);
    expect(restoredSched?.ojtDutyMode).toBe('rotating');
    expect(restoredSched?.ojtShiftPatternId).toBe(sp.id);

    const restoredSp = await db.shiftPatterns.get(sp.id);
    expect(restoredSp?.attendanceLogs).toEqual({
      '2026-09-02': 'attended',
      '2026-09-03': 'absent',
    });
  });

  it('defaults missing scheduleType to class for v6 backups and rejects schemaVersion > 7', async () => {
    const exported = await exportEncryptedBackup('pw-1');
    await expect(inspectBackupContent(exported.content, 'wrong-pw')).rejects.toThrow(
      InvalidBackupPassphraseError,
    );

    const v6Payload = encryptUsingMobileWireFormat(
      {
        schemaVersion: 6,
        app: 'iSked',
        exportedAt: '2026-10-05T00:00:00.000Z',
        data: {
          schedules: [{ id: 's-v6', title: 'Legacy Class', isActive: true }],
          scheduleEntries: [],
          imports: [],
          userPreferences: [{ id: 1 }],
          attendanceLogs: [],
          attendanceLogDuplicates: [],
          assignments: [],
          grades: [],
          studySessions: [],
        },
      },
      'pw-v6',
    );
    await restoreFromBackupContent(v6Payload, 'pw-v6');
    const restoredLegacy = await db.schedules.get('s-v6');
    expect(restoredLegacy?.scheduleType).toBe('class');

    const futurePayload = encryptUsingMobileWireFormat(
      { schemaVersion: 8, app: 'iSked', exportedAt: '2026-10-05T00:00:00.000Z', data: {} },
      'pw-1',
    );
    await expect(inspectBackupContent(futurePayload, 'pw-1')).rejects.toThrow(
      BackupValidationError,
    );

    await expect(
      inspectBackupContent('x'.repeat(MAX_BACKUP_BYTES + 1), 'pw-1'),
    ).rejects.toThrow(/too large/i);

    await expect(
      restoreFromBackupContent(exported.content, 'pw-1', {
        beginRestore: () => {
          throw new Error('Save or reset your study timer before restoring a backup.');
        },
      }),
    ).rejects.toThrow(/study timer/i);
  });

  it('validates OJT shiftPattern refs, duplicate entry refs, attendance dates/statuses, and enums', () => {
    const basePayload = () => ({
      schemaVersion: 7,
      app: 'iSked',
      exportedAt: '2026-10-05T10:00:00.000Z',
      data: {
        schedules: [
          {
            id: 's1',
            title: 'Schedule 1',
            isActive: true,
            scheduleType: 'class',
            ojtShiftPatternId: null as string | null,
          },
        ],
        scheduleEntries: [
          {
            id: 'e1',
            scheduleId: 's1',
            title: 'Math',
            dayOfWeek: 1,
            startTime: '08:00',
            endTime: '09:00',
          },
        ],
        imports: [{ id: 'i1', fileName: 'sched.pdf', sourceType: 'pdf' }],
        userPreferences: [
          {
            id: 1,
            themeMode: 'dark',
            timeFormat: '24h',
            defaultScheduleView: 'week',
          },
        ],
        attendanceLogs: [{ id: 'a1', entryId: 'e1', date: '2026-10-05', status: 'attended' }],
        attendanceLogDuplicates: [
          { id: 'ad1', entryId: 'e1', date: '2026-10-05', status: 'absent' },
        ],
        assignments: [
          { id: 'as1', title: 'HW1', dueDate: '2026-10-10T00:00:00.000Z', type: 'assignment' },
        ],
        grades: [],
        studySessions: [],
        shiftPatterns: [],
      },
    });

    expect(() => validateBackupPayload(basePayload())).not.toThrow();

    const badShiftRef = basePayload();
    badShiftRef.data.schedules[0].ojtShiftPatternId = 'missing-sp';
    expect(() => validateBackupPayload(badShiftRef)).toThrow(BackupValidationError);

    const badDupRef = basePayload();
    badDupRef.data.attendanceLogDuplicates[0].entryId = 'missing-entry';
    expect(() => validateBackupPayload(badDupRef)).toThrow(BackupValidationError);

    const badLogDate = basePayload();
    badLogDate.data.attendanceLogs[0].date = '10/05/2026';
    expect(() => validateBackupPayload(badLogDate)).toThrow(BackupValidationError);

    const badDupStatus = basePayload();
    badDupStatus.data.attendanceLogDuplicates[0].status = 'late';
    expect(() => validateBackupPayload(badDupStatus)).toThrow(BackupValidationError);

    const badImportSource = basePayload();
    badImportSource.data.imports[0].sourceType = 'docx';
    expect(() => validateBackupPayload(badImportSource)).toThrow(BackupValidationError);

    const badAssignType = basePayload();
    badAssignType.data.assignments[0].type = 'lab';
    expect(() => validateBackupPayload(badAssignType)).toThrow(BackupValidationError);

    const badTheme = basePayload();
    badTheme.data.userPreferences[0].themeMode = 'sepia';
    expect(() => validateBackupPayload(badTheme)).toThrow(BackupValidationError);

    const badTimeFormat = basePayload();
    badTimeFormat.data.userPreferences[0].timeFormat = 'military';
    expect(() => validateBackupPayload(badTimeFormat)).toThrow(BackupValidationError);

    const badView = basePayload();
    badView.data.userPreferences[0].defaultScheduleView = 'month';
    expect(() => validateBackupPayload(badView)).toThrow(BackupValidationError);
  });
});
