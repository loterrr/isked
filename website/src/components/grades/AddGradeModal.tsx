import React, { useEffect, useState } from 'react';
import type { GpaScaleType, Grade } from '../../types/models';
import { upsertGrade } from '../../data/repositories';
import { NeoModal } from '../neo/NeoModal';
import { NeoInput } from '../neo/NeoInput';
import { NeoButton } from '../neo/NeoButton';

interface AddGradeModalProps {
  open: boolean;
  scaleType: GpaScaleType;
  existing?: Grade | null;
  onClose: () => void;
}

export function AddGradeModal({
  open,
  scaleType,
  existing = null,
  onClose,
}: AddGradeModalProps) {
  const [subjectTitle, setSubjectTitle] = useState('');
  const [courseCode, setCourseCode] = useState('');
  const [gradeValue, setGradeValue] = useState('');
  const [units, setUnits] = useState('3');
  const [term, setTerm] = useState('');
  const [errorMsg, setErrorMsg] = useState('');

  useEffect(() => {
    if (!open) return;
    if (existing) {
      setSubjectTitle(existing.subjectTitle);
      setCourseCode(existing.courseCode ?? '');
      setGradeValue(String(existing.grade));
      setUnits(String(existing.units));
      setTerm(existing.term ?? '');
    } else {
      setSubjectTitle('');
      setCourseCode('');
      setGradeValue('');
      setUnits('3');
      setTerm('');
    }
    setErrorMsg('');
  }, [open, existing]);

  const hint =
    scaleType === 'philippine'
      ? 'Enter numeric grade from 1.00 (highest) to 5.00 (failing).'
      : scaleType === 'us'
        ? 'Enter GPA points from 0.00 to 4.00.'
        : 'Enter percentage grade from 0 to 100.';

  const dirty =
    existing !== null
      ? subjectTitle !== existing.subjectTitle ||
        gradeValue !== String(existing.grade) ||
        courseCode !== (existing.courseCode ?? '') ||
        units !== String(existing.units) ||
        term !== (existing.term ?? '')
      : subjectTitle.trim().length > 0 ||
        gradeValue.trim().length > 0 ||
        courseCode.trim().length > 0 ||
        term.trim().length > 0;

  const handleSubmit = async (event: React.FormEvent) => {
    event.preventDefault();
    const numericGrade = Number.parseFloat(gradeValue);
    const numericUnits = Number.parseFloat(units);
    if (!subjectTitle.trim()) {
      setErrorMsg('Enter a subject name.');
      return;
    }
    const maxAllowed = scaleType === 'philippine' ? 5 : scaleType === 'us' ? 4 : 100;
    const minAllowed = scaleType === 'philippine' ? 1 : 0;
    if (!Number.isFinite(numericGrade) || numericGrade < minAllowed || numericGrade > maxAllowed) {
      setErrorMsg(`Grade must be between ${minAllowed} and ${maxAllowed}.`);
      return;
    }
    if (!Number.isFinite(numericUnits) || numericUnits <= 0) {
      setErrorMsg('Units must be greater than 0.');
      return;
    }

    const isPassed =
      scaleType === 'philippine'
        ? numericGrade <= 3.0
        : scaleType === 'us'
          ? numericGrade >= 1.0
          : numericGrade >= 75;

    await upsertGrade({
      id: existing?.id,
      scheduleId: existing?.scheduleId ?? null,
      subjectTitle: subjectTitle.trim(),
      courseCode: courseCode.trim() || null,
      grade: numericGrade,
      units: numericUnits,
      term: term.trim() || null,
      isPassed,
    });
    onClose();
  };

  return (
    <NeoModal
      open={open}
      title={existing ? 'Edit Grade' : 'Add Course Grade'}
      dirty={dirty}
      onClose={onClose}
    >
      <form onSubmit={handleSubmit} className="space-y-4">
        <NeoInput
          label="Subject Name"
          required
          value={subjectTitle}
          onChange={(e) => setSubjectTitle(e.target.value)}
          placeholder="e.g. Data Structures & Algorithms"
          autoFocus
        />

        <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
          <NeoInput
            label="Course Code (optional)"
            value={courseCode}
            onChange={(e) => setCourseCode(e.target.value)}
            placeholder="e.g. CS 201"
          />
          <NeoInput
            label="Term / Semester (optional)"
            value={term}
            onChange={(e) => setTerm(e.target.value)}
            placeholder="e.g. 1st Sem 2026-2027"
          />
        </div>

        <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
          <NeoInput
            label="Grade"
            hint={hint}
            type="number"
            step="0.01"
            required
            value={gradeValue}
            onChange={(e) => setGradeValue(e.target.value)}
          />
          <NeoInput
            label="Units"
            type="number"
            step="0.5"
            min="0.5"
            required
            value={units}
            onChange={(e) => setUnits(e.target.value)}
          />
        </div>

        {errorMsg && (
          <p role="alert" className="text-xs font-bold text-[var(--danger)]">
            {errorMsg}
          </p>
        )}

        <div className="flex justify-end gap-2 pt-1">
          <NeoButton variant="secondary" onClick={onClose}>
            Cancel
          </NeoButton>
          <NeoButton type="submit" variant="primary">
            Save Grade
          </NeoButton>
        </div>
      </form>
    </NeoModal>
  );
}
