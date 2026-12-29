import { loadMappings } from 'common/assets';

import { loadedMappings } from '../../assets';

export function handleLoadAssets(payload: Record<string, string>): void {
  loadMappings(payload, loadedMappings);
}
