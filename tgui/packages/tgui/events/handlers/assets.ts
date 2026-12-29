import { loadMappings } from 'common/assets';

import { loadedMappings } from '../../assets';
import { loadIconMap } from '../../iconMap';

export function handleLoadAssets(payload: Record<string, string>): void {
  loadMappings(payload, loadedMappings);
  if (payload['icon_ref_map.json']) {
    loadIconMap();
  }
}
