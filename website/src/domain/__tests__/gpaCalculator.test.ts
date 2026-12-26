import { calculateGpa, calculateWhatIf, computeProgressionTrend } from '../gpaCalculator';

describe('gpaCalculator', () => {
  it('computes weighted GPA and Latin honors on Philippine 1.0-5.0 scale', () => {
    const summary = calculateGpa(
      [
        { grade: 1.25, units: 3, isPassed: true },
        { grade: 1.5, units: 3, isPassed: true },
      ],
      'philippine',
    );
    expect(summary.gpa).toBe(1.38);
    expect(summary.totalUnits).toBe(6);
    expect(summary.honorsStanding).toBe('Magna Cum Laude Standing');
  });

  it('evaluates What-If feasibility using raw unrounded requiredGrade', () => {
    // Average 1.25 over 3 units; target 1.12 over 3 more units -> rawRequired = 0.99 -> impossible
    const current = calculateGpa([{ grade: 1.25, units: 3, isPassed: true }], 'philippine');
    const result = calculateWhatIf({
      currentSummary: current,
      targetGpa: 1.12,
      remainingUnits: 3,
      scaleType: 'philippine',
    });
    expect(result.feasibility).toBe('impossible');

    // Boundary check: rawRequired 0.996 rounds to 1.00 but must still be impossible.
    const boundaryCurrent = calculateGpa([{ grade: 1.004, units: 1, isPassed: true }], 'philippine');
    const boundaryResult = calculateWhatIf({
      currentSummary: boundaryCurrent,
      targetGpa: 1.0,
      remainingUnits: 1,
      scaleType: 'philippine',
    });
    expect(boundaryResult.feasibility).toBe('impossible');
  });

  it('sorts progression terms chronologically by academic calendar rather than string order', () => {
    const trend = computeProgressionTrend(
      [
        {
          term: 'Summer 2025-2026',
          grade: 1.5,
          units: 3,
          isPassed: true,
          createdAt: new Date('2026-06-01'),
        },
        {
          term: '2nd Sem 2025-2026',
          grade: 1.25,
          units: 3,
          isPassed: true,
          createdAt: new Date('2026-01-15'),
        },
        {
          term: '1st Sem 2025-2026',
          grade: 1.75,
          units: 3,
          isPassed: true,
          createdAt: new Date('2025-08-15'),
        },
      ],
      'philippine',
    );
    expect(trend.map((p) => p.termName)).toEqual([
      '1st Sem 2025-2026',
      '2nd Sem 2025-2026',
      'Summer 2025-2026',
    ]);
  });
});
