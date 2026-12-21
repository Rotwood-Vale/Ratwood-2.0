/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

export const loadedMappings: Record<string, string> = {};

export const resolveAsset = (name: string): string =>
  loadedMappings[name] || name;
