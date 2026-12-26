import { useState } from 'react';
import { NeoBadge } from '../components/neo/NeoBadge';
import { neoButtonClasses } from '../components/neo/NeoButton';

type Tab = 'today' | 'ojt' | 'grades';
type Mark = 'present' | 'absent' | 'none';

const SCANNED = [
  { id: 'a', name: 'Data Structures', time: '8:00 – 9:30 AM', room: 'Room 304', color: '#FF5A36' },
  { id: 'b', name: 'Calculus', time: '10:00 – 11:30 AM', room: 'Hall 210', color: '#00C9A7' },
  { id: 'c', name: 'Databases', time: '1:30 – 3:00 PM', room: 'Lab 2', color: '#FFC800' },
];

const TAB_LABELS: Array<[Tab, string]> = [
  ['today', 'Today'],
  ['ojt', 'OJT Hours'],
  ['grades', 'Grades'],
];

export function AppDemo() {
  const [tab, setTab] = useState<Tab>('today');
  const [scanState, setScanState] = useState<'idle' | 'scanning' | 'done'>('idle');
  const [marks, setMarks] = useState<Record<string, Mark>>({});
  const [days, setDays] = useState(37);
  const [target, setTarget] = useState(1.5);

  const required = 486;
  const done = Math.min(required, 20 + days * 8 - days);
  const pct = Math.round((done / required) * 100);
  const needed = (target * 48 - 1.6 * 30) / 18;

  const scan = () => {
    setScanState('scanning');
    window.setTimeout(() => setScanState('done'), 900);
  };

  const toggle = (id: string, next: Mark) =>
    setMarks((prev) => ({ ...prev, [id]: prev[id] === next ? 'none' : next }));

  return (
    <div className="mx-auto w-full max-w-sm rounded-[28px] neo-border neo-shadow-lg bg-[var(--bg-canvas)] overflow-hidden">
      <div className="flex border-b-2 border-[var(--outline)] bg-[var(--bg-subtle)]" role="tablist" aria-label="App demo screens">
        {TAB_LABELS.map(([id, label]) => (
          <button
            key={id}
            type="button"
            role="tab"
            aria-selected={tab === id}
            onClick={() => setTab(id)}
            className={`neo-touch-target flex-1 px-2 py-3 font-display text-sm font-bold cursor-pointer ${
              tab === id ? 'bg-[var(--yellow)] text-[#1E293B]' : 'text-[var(--text-primary)]'
            }`}
          >
            {label}
          </button>
        ))}
      </div>

      <div className="min-h-[340px] p-4">
        {tab === 'today' && (
          <div className="space-y-3">
            <div className="flex items-center justify-between">
              <h3 className="font-display text-lg font-bold">Today’s Classes</h3>
              <NeoBadge tone="teal">Demo</NeoBadge>
            </div>
            {scanState !== 'done' ? (
              <div className="rounded-2xl border-2 border-dashed border-[var(--outline)] bg-[var(--bg-surface)] p-5 text-center space-y-3">
                <p className="text-sm text-[var(--text-muted)]">
                  {scanState === 'scanning' ? 'Reading your schedule…' : 'Try it: pretend you uploaded a photo of your schedule.'}
                </p>
                <button
                  type="button"
                  onClick={scan}
                  disabled={scanState === 'scanning'}
                  className={neoButtonClasses({ variant: 'primary', size: 'md' })}
                >
                  {scanState === 'scanning' ? 'Scanning…' : 'Scan a Photo'}
                </button>
              </div>
            ) : (
              <ul className="space-y-2.5">
                {SCANNED.map((c) => {
                  const m = marks[c.id] ?? 'none';
                  return (
                    <li key={c.id} className="rounded-xl neo-border bg-[var(--bg-surface)] p-3">
                      <div className="flex items-start gap-2.5">
                        <span className="mt-1 h-3.5 w-3.5 shrink-0 rounded-full border-2 border-[var(--outline)]" style={{ backgroundColor: c.color }} aria-hidden="true" />
                        <div className="min-w-0">
                          <p className="font-display text-base font-bold leading-tight">{c.name}</p>
                          <p className="text-xs text-[var(--text-muted)]">{c.time} · {c.room}</p>
                        </div>
                      </div>
                      <div className="mt-2 flex gap-1.5">
                        {(['present', 'absent'] as const).map((k) => (
                          <button
                            key={k}
                            type="button"
                            aria-pressed={m === k}
                            onClick={() => toggle(c.id, k)}
                            className={`neo-touch-target rounded-lg border-2 border-[var(--outline)] px-3 py-1 text-xs font-bold cursor-pointer ${
                              m === k ? (k === 'present' ? 'bg-[var(--teal)] text-[#1E293B]' : 'bg-[var(--coral-cta)] text-white') : 'bg-[var(--bg-subtle)]'
                            }`}
                          >
                            {k === 'present' ? 'Present' : 'Absent'}
                          </button>
                        ))}
                      </div>
                    </li>
                  );
                })}
              </ul>
            )}
          </div>
        )}

        {tab === 'ojt' && (
          <div className="space-y-4 text-center">
            <h3 className="font-display text-lg font-bold text-left">OJT Hours</h3>
            <div
              className="mx-auto grid h-32 w-32 place-items-center rounded-full neo-border"
              style={{ background: `conic-gradient(var(--teal) ${pct * 3.6}deg, var(--bg-subtle) 0deg)` }}
              role="img"
              aria-label={`${pct} percent complete`}
            >
              <div className="grid h-24 w-24 place-items-center rounded-full bg-[var(--bg-surface)] font-display text-2xl font-bold">{pct}%</div>
            </div>
            <p className="text-sm text-[var(--text-muted)]">{done} of {required} hours done</p>
            <button type="button" onClick={() => setDays((d) => Math.min(d + 1, 60))} className={neoButtonClasses({ variant: 'teal', size: 'md' })}>
              I was Present today (+7h)
            </button>
          </div>
        )}

        {tab === 'grades' && (
          <div className="space-y-3">
            <h3 className="font-display text-lg font-bold">Grade Goal Calculator</h3>
            <p className="text-sm text-[var(--text-muted)]">Drag to pick the average you want.</p>
            <label htmlFor="demo-target" className="block text-sm font-semibold">
              Goal: {target.toFixed(2)}
            </label>
            <input id="demo-target" type="range" min={1} max={3} step={0.05} value={target} onChange={(e) => setTarget(Number(e.target.value))} className="w-full" />
            <div className="rounded-xl neo-border bg-[var(--yellow-soft)] p-3 text-sm font-semibold" role="status">
              {needed < 1
                ? 'That goal is out of reach this term.'
                : `Aim for about ${needed.toFixed(2)} across your next 18 units.`}
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
