import { render, screen, fireEvent, waitFor } from '@testing-library/react';
import { MemoryRouter, Route, Routes } from 'react-router-dom';
import { ToastProvider } from '../../state/ToastContext';
import { db } from '../../data/db';
import { resetAllLocalData } from '../../data/repositories';
import { ImportPage } from '../ImportPage';
import { ImportReviewPage } from '../ImportReviewPage';
import { SchedulePage } from '../SchedulePage';

function renderImportRoutes(initialPath: string) {
  return render(
    <ToastProvider>
      <MemoryRouter initialEntries={[initialPath]}>
        <Routes>
          <Route path="/import" element={<ImportPage />} />
          <Route path="/import/review" element={<ImportReviewPage />} />
          <Route path="/schedule" element={<SchedulePage />} />
        </Routes>
      </MemoryRouter>
    </ToastProvider>,
  );
}

describe('ImportPage & ImportReviewPage', () => {
  beforeEach(async () => {
    localStorage.clear();
    await resetAllLocalData();
  });

  it('shows recovery state when visiting /import/review directly without scan data', () => {
    renderImportRoutes('/import/review');
    expect(screen.getByText('Scan Results Unavailable')).toBeInTheDocument();
    expect(screen.getByRole('link', { name: /scan or import schedule/i })).toBeInTheDocument();
  });

  it('parses pasted study-load text and saves reviewed schedule into IndexedDB', async () => {
    renderImportRoutes('/import');
    fireEvent.click(screen.getByRole('tab', { name: /paste or upload text/i }));
    fireEvent.change(screen.getByLabelText(/schedule text or csv content/i), {
      target: {
        value: 'CS 201 Data Structures Mon 08:00-09:30 Room 304',
      },
    });
    fireEvent.click(screen.getByRole('button', { name: /check my classes/i }));

    expect(await screen.findByText('Check Your Classes')).toBeInTheDocument();
    fireEvent.change(screen.getByLabelText(/schedule title/i), {
      target: { value: 'Fall Portal Load' },
    });
    fireEvent.click(screen.getByRole('button', { name: /save schedule/i }));

    await waitFor(async () => {
      expect(await db.schedules.count()).toBe(1);
      expect(await db.scheduleEntries.count()).toBe(1);
      expect(await db.imports.count()).toBe(1);
    });
  });

  it('rejects oversized .csv/.txt files above 5 MB', async () => {
    const { container } = renderImportRoutes('/import');
    fireEvent.click(screen.getByRole('tab', { name: /paste or upload text/i }));

    const fileInput = container.querySelector('input[type="file"][accept*=".csv"]') as HTMLInputElement;
    expect(fileInput).not.toBeNull();

    const oversizedFile = new File(['a'], 'huge.csv', { type: 'text/csv' });
    Object.defineProperty(oversizedFile, 'size', { value: 6 * 1024 * 1024 });

    fireEvent.change(fileInput, { target: { files: [oversizedFile] } });
    expect(await screen.findByText(/maximum 5 mb/i)).toBeInTheDocument();
  });
});
