import { render, screen, fireEvent } from '@testing-library/react';
import { NeoModal } from '../NeoModal';

describe('NeoModal', () => {
  it('opens using showModal and links aria-labelledby without redundant role', () => {
    const showModalSpy = vi.spyOn(HTMLDialogElement.prototype, 'showModal');
    render(
      <NeoModal open title="Edit Schedule" onClose={vi.fn()}>
        <p>Modal content</p>
      </NeoModal>,
    );

    const dialog = document.querySelector('dialog');
    expect(dialog).toBeInTheDocument();
    expect(showModalSpy).toHaveBeenCalled();
    expect(dialog).not.toHaveAttribute('role');
    expect(dialog).not.toHaveAttribute('aria-modal');
    const heading = screen.getByRole('heading', { name: 'Edit Schedule' });
    expect(dialog?.getAttribute('aria-labelledby')).toBe(heading.id);
    showModalSpy.mockRestore();
  });

  it('prevents closing when dirty and prompts before discarding', () => {
    const onClose = vi.fn();
    render(
      <NeoModal open title="Course Form" dirty onClose={onClose}>
        <p>Unsaved edits</p>
      </NeoModal>,
    );

    const dialog = document.querySelector('dialog')!;
    fireEvent(dialog, new Event('cancel', { cancelable: true }));
    expect(onClose).not.toHaveBeenCalled();
    expect(screen.getByText(/unsaved changes/i)).toBeVisible();

    fireEvent.click(screen.getByRole('button', { name: /discard changes/i }));
    expect(onClose).toHaveBeenCalledTimes(1);
  });
});
