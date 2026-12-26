import { useEffect, useState } from 'react';
import { readOperationalSettings } from './operationalSettings';
import type { OperationalSettings } from '../types/models';

export function useOperationalSettings(): OperationalSettings {
  const [settings, setSettings] = useState<OperationalSettings>(readOperationalSettings);

  useEffect(() => {
    const sync = () => setSettings(readOperationalSettings());
    window.addEventListener('isked:settings-changed', sync);
    window.addEventListener('storage', sync);
    return () => {
      window.removeEventListener('isked:settings-changed', sync);
      window.removeEventListener('storage', sync);
    };
  }, []);

  return settings;
}
