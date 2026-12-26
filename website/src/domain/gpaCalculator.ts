import type { GpaScaleType } from '../types/models';

export type WhatIfFeasibility = 'alreadySecured' | 'achievable' | 'impossible' | 'unrealistic';

export interface GpaSummary {
  gpa: number;
  totalUnits: number;
  totalGradePoints: number;
  totalSubjects: number;
  passedSubjects: number;
  failedSubjects: number;
  scaleType: GpaScaleType;
  honorsStanding: string;
}

export interface WhatIfResult {
  requiredGrade: number;
  feasibility: WhatIfFeasibility;
  message: string;
  targetGpa: number;
  remainingUnits: number;
  honorsStanding: string;
}

export interface TermGpaPoint {
  termName: string;
  termGpa: number;
  cumulativeGpa: number;
  termUnits: number;
  cumulativeUnits: number;
  subjectCount: number;
  recordedDate: Date | null;
}

function roundTwo(value: number): number {
  return Number.parseFloat(value.toFixed(2));
}

export function evaluateHonors(gpa: number, scale: GpaScaleType): string {
  if (gpa <= 0) return 'No grades yet';

  switch (scale) {
    case 'philippine':
      if (gpa <= 1.25) return 'Summa Cum Laude Standing';
      if (gpa <= 1.5) return 'Magna Cum Laude Standing';
      if (gpa <= 1.75) return 'Cum Laude Standing';
      if (gpa <= 2.0) return 'Dean’s List Eligible';
      if (gpa <= 3.0) return 'In Good Standing';
      return 'Academic Warning';
    case 'us':
      if (gpa >= 3.9) return 'Summa Cum Laude Standing';
      if (gpa >= 3.7) return 'Magna Cum Laude Standing';
      if (gpa >= 3.5) return 'Cum Laude Standing';
      if (gpa >= 3.0) return 'Dean’s List Eligible';
      if (gpa >= 2.0) return 'In Good Standing';
      return 'Academic Warning';
    case 'percentage':
      if (gpa >= 96) return 'Highest Honors';
      if (gpa >= 92) return 'High Honors';
      if (gpa >= 88) return 'With Honors';
      if (gpa >= 75) return 'Passing';
      return 'Needs Improvement';
  }
}

export function emptyGpaSummary(scaleType: GpaScaleType): GpaSummary {
  return {
    gpa: 0,
    totalUnits: 0,
    totalGradePoints: 0,
    totalSubjects: 0,
    passedSubjects: 0,
    failedSubjects: 0,
    scaleType,
    honorsStanding: 'No grades yet',
  };
}

export function calculateGpa(
  courses: ReadonlyArray<{ grade: number; units: number; isPassed: boolean }>,
  scaleType: GpaScaleType = 'philippine',
): GpaSummary {
  if (courses.length === 0) {
    return emptyGpaSummary(scaleType);
  }

  let totalUnits = 0;
  let weightedSum = 0;
  let passedSubjects = 0;
  let failedSubjects = 0;

  for (const course of courses) {
    const units = course.units <= 0 ? 1 : course.units;
    totalUnits += units;
    weightedSum += course.grade * units;
    if (course.isPassed) {
      passedSubjects++;
    } else {
      failedSubjects++;
    }
  }

  const rawGpa = totalUnits > 0 ? weightedSum / totalUnits : 0;
  return {
    gpa: roundTwo(rawGpa),
    totalUnits,
    totalGradePoints: weightedSum,
    totalSubjects: courses.length,
    passedSubjects,
    failedSubjects,
    scaleType,
    honorsStanding: evaluateHonors(rawGpa, scaleType),
  };
}

export function calculateWhatIf(params: {
  currentSummary: GpaSummary;
  targetGpa: number;
  remainingUnits: number;
  scaleType?: GpaScaleType;
}): WhatIfResult {
  const scaleType = params.scaleType ?? 'philippine';
  const honorsStanding = evaluateHonors(params.targetGpa, scaleType);

  if (params.remainingUnits <= 0) {
    return {
      requiredGrade: params.currentSummary.gpa,
      feasibility: 'unrealistic',
      message: 'Enter remaining units to calculate required grade.',
      targetGpa: params.targetGpa,
      remainingUnits: 0,
      honorsStanding,
    };
  }

  const currentUnits = params.currentSummary.totalUnits;
  const currentPoints = params.currentSummary.totalGradePoints;
  const totalUnits = currentUnits + params.remainingUnits;
  const targetTotalPoints = params.targetGpa * totalUnits;
  const remainingPoints = targetTotalPoints - currentPoints;
  const rawRequired = remainingPoints / params.remainingUnits;
  const requiredGrade = roundTwo(rawRequired);

  switch (scaleType) {
    case 'philippine':
      if (rawRequired < 1.0) {
        return {
          requiredGrade,
          feasibility: 'impossible',
          message: `Requires ${requiredGrade.toFixed(2)} which exceeds the perfect 1.00 grade ceiling.`,
          targetGpa: params.targetGpa,
          remainingUnits: params.remainingUnits,
          honorsStanding,
        };
      }
      if (currentUnits > 0 && rawRequired >= 3.0 && params.currentSummary.gpa <= params.targetGpa) {
        return {
          requiredGrade,
          feasibility: 'alreadySecured',
          message: `Target already secured! Passing your next ${params.remainingUnits} units will maintain this standing.`,
          targetGpa: params.targetGpa,
          remainingUnits: params.remainingUnits,
          honorsStanding,
        };
      }
      if (rawRequired > 3.0) {
        return {
          requiredGrade,
          feasibility: 'unrealistic',
          message: `Requires an average of ${requiredGrade.toFixed(2)}, which is below passing grade (3.00).`,
          targetGpa: params.targetGpa,
          remainingUnits: params.remainingUnits,
          honorsStanding,
        };
      }
      return {
        requiredGrade,
        feasibility: 'achievable',
        message: `Aim for a ${requiredGrade.toFixed(2)} average across your next ${params.remainingUnits} units.`,
        targetGpa: params.targetGpa,
        remainingUnits: params.remainingUnits,
        honorsStanding,
      };

    case 'us':
      if (rawRequired > 4.0) {
        return {
          requiredGrade,
          feasibility: 'impossible',
          message: `Requires ${requiredGrade.toFixed(2)} which exceeds the maximum 4.00 GPA.`,
          targetGpa: params.targetGpa,
          remainingUnits: params.remainingUnits,
          honorsStanding,
        };
      }
      if (rawRequired <= 0.0) {
        return {
          requiredGrade,
          feasibility: 'alreadySecured',
          message: 'Target secured! Passing your remaining courses will achieve this goal.',
          targetGpa: params.targetGpa,
          remainingUnits: params.remainingUnits,
          honorsStanding,
        };
      }
      return {
        requiredGrade,
        feasibility: 'achievable',
        message: `Aim for a ${requiredGrade.toFixed(2)} GPA across your next ${params.remainingUnits} units.`,
        targetGpa: params.targetGpa,
        remainingUnits: params.remainingUnits,
        honorsStanding,
      };

    case 'percentage':
      if (rawRequired > 100.0) {
        return {
          requiredGrade,
          feasibility: 'impossible',
          message: `Requires ${requiredGrade.toFixed(1)}% which exceeds 100%.`,
          targetGpa: params.targetGpa,
          remainingUnits: params.remainingUnits,
          honorsStanding,
        };
      }
      if (rawRequired <= 0.0) {
        return {
          requiredGrade,
          feasibility: 'alreadySecured',
          message: 'Target secured! Passing courses will achieve this goal.',
          targetGpa: params.targetGpa,
          remainingUnits: params.remainingUnits,
          honorsStanding,
        };
      }
      return {
        requiredGrade,
        feasibility: 'achievable',
        message: `Aim for ${requiredGrade.toFixed(1)}% across your next ${params.remainingUnits} units.`,
        targetGpa: params.targetGpa,
        remainingUnits: params.remainingUnits,
        honorsStanding,
      };
  }
}

export function computeProgressionTrend(
  courses: ReadonlyArray<{
    term: string;
    grade: number;
    units: number;
    isPassed: boolean;
    createdAt: Date;
  }>,
  _scaleType: GpaScaleType = 'philippine',
): TermGpaPoint[] {
  if (courses.length === 0) return [];

  const termGroups = new Map<
    string,
    Array<{ term: string; grade: number; units: number; isPassed: boolean; createdAt: Date }>
  >();

  for (const course of courses) {
    const key = course.term.trim() || 'General';
    const list = termGroups.get(key) ?? [];
    list.push(course);
    termGroups.set(key, list);
  }

  const dateFor = (term: string, dates: Date[]): number => {
    const earliest = dates.reduce((min, d) => (d.getTime() < min.getTime() ? d : min), dates[0]);
    const match = /\b((?:19|20)\d{2})(?:\s*[-/\u2013]\s*((?:19|20)\d{2}))?\b/.exec(term);
    if (!match) return earliest.getTime();
    let year = Number.parseInt(match[1], 10);
    const lower = term.toLowerCase();
    let month = 0; // Jan (0-indexed)
    if (
      lower.includes('fall') ||
      lower.includes('autumn') ||
      lower.includes('1st') ||
      lower.includes('first')
    ) {
      month = 7; // August
    } else if (
      lower.includes('summer') ||
      lower.includes('3rd') ||
      lower.includes('third')
    ) {
      month = 5; // June
      if (match[2]) year = Number.parseInt(match[2], 10);
    } else if (
      lower.includes('2nd') ||
      lower.includes('second') ||
      lower.includes('spring')
    ) {
      if (match[2]) year = Number.parseInt(match[2], 10);
    }
    return new Date(year, month, 1).getTime();
  };

  const orderedTerms = Array.from(termGroups.entries()).sort((a, b) => {
    const order =
      dateFor(a[0], a[1].map((c) => c.createdAt)) -
      dateFor(b[0], b[1].map((c) => c.createdAt));
    return order !== 0 ? order : a[0].localeCompare(b[0]);
  });

  const trend: TermGpaPoint[] = [];
  let runningWeightedSum = 0;
  let runningCumulativeUnits = 0;

  for (const [termName, termCourses] of orderedTerms) {
    let termWeightedSum = 0;
    let termUnits = 0;
    let earliestDate: Date | null = null;

    for (const c of termCourses) {
      const u = c.units <= 0 ? 1 : c.units;
      termUnits += u;
      termWeightedSum += c.grade * u;
      if (!earliestDate || c.createdAt.getTime() < earliestDate.getTime()) {
        earliestDate = c.createdAt;
      }
    }

    const termGpa = termUnits > 0 ? termWeightedSum / termUnits : 0;
    runningWeightedSum += termWeightedSum;
    runningCumulativeUnits += termUnits;
    const cumulativeGpa = runningCumulativeUnits > 0 ? runningWeightedSum / runningCumulativeUnits : 0;

    trend.push({
      termName,
      termGpa: roundTwo(termGpa),
      cumulativeGpa: roundTwo(cumulativeGpa),
      termUnits,
      cumulativeUnits: runningCumulativeUnits,
      subjectCount: termCourses.length,
      recordedDate: earliestDate,
    });
  }

  return trend;
}
