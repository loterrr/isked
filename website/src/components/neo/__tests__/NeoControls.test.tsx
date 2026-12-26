import { useState } from 'react';
import { render, screen, fireEvent } from '@testing-library/react';
import { NeoTabs } from '../NeoTabs';
import { NeoToggle } from '../NeoToggle';

function TabsHarness() {
  const [val, setVal] = useState<'week' | 'day' | 'list'>('week');
  return (
    <NeoTabs
      value={val}
      onChange={setVal}
      items={[
        { id: 'week', label: 'Week' },
        { id: 'day', label: 'Day' },
        { id: 'list', label: 'List' },
      ]}
    />
  );
}

describe('NeoTabs & NeoToggle', () => {
  it('supports arrow-key navigation and roving tabindex across tabs', () => {
    render(<TabsHarness />);
    const weekTab = screen.getByRole('tab', { name: 'Week' });
    const dayTab = screen.getByRole('tab', { name: 'Day' });
    const listTab = screen.getByRole('tab', { name: 'List' });

    expect(weekTab).toHaveAttribute('tabindex', '0');
    expect(dayTab).toHaveAttribute('tabindex', '-1');

    weekTab.focus();
    fireEvent.keyDown(weekTab, { key: 'ArrowRight' });
    expect(dayTab).toHaveAttribute('aria-selected', 'true');
    expect(dayTab).toHaveFocus();

    fireEvent.keyDown(dayTab, { key: 'End' });
    expect(listTab).toHaveAttribute('aria-selected', 'true');
    expect(listTab).toHaveFocus();

    fireEvent.keyDown(listTab, { key: 'Home' });
    expect(weekTab).toHaveAttribute('aria-selected', 'true');
  });

  it('generates an accessible label linkage when NeoToggle id is omitted', () => {
    const onChange = vi.fn();
    render(
      <NeoToggle
        label="Enable reminders"
        description="Runs while tab stays open"
        checked={false}
        onChange={onChange}
      />,
    );

    const toggle = screen.getByRole('switch', { name: 'Enable reminders' });
    expect(toggle).toHaveAccessibleDescription('Runs while tab stays open');
    fireEvent.click(toggle);
    expect(onChange).toHaveBeenCalledWith(true);
  });
});
