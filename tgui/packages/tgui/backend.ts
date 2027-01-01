/**
 * @file
 * @copyright 2020 Aleksej Komarov
 * @license MIT
 */

import { sendAct } from './events/act';
import { backendStateAtom, sharedAtom, store } from './events/store';
import type { BackendState } from './events/types';

export { sendAct };

export type ActFunctionType = (action: string, payload?: object) => void;
export type RoutedActFunctionType = (
  action: string,
  payload?: object,
  routeId?: string | null,
) => void;

/**
 * Get data from tgui backend.
 *
 * Includes the `act` function for performing DM actions.
 */
export function useBackend<TData>(): BackendState<TData> {
  const state = store.get(backendStateAtom);

  return {
    ...state,
    act: sendAct,
    data: state.data as TData,
  };
}

/**
 * A tuple that contains the state and a setter function for it.
 */
type StateWithSetter<T> = [T, (nextState: T) => void];

/**
 * Allocates state in the Jotai store without sharing it with other clients.
 *
 * Use it when you want to have a stateful variable in your component
 * that persists between renders, but will be forgotten after you close
 * the UI.
 *
 * It is a lot more performant than `setSharedState`.
 *
 * @param key Key which uniquely identifies this state in the store.
 * @param initialState Initializes your global variable with this value.
 * @deprecated Use useState and useEffect when you can. Pass the state as a prop.
 */
export const useLocalState = <T>(
  key: string,
  initialState: T,
): StateWithSetter<T> => {
  const sharedStates = store.get(sharedAtom);
  const sharedState = key in sharedStates ? sharedStates[key] : initialState;

  return [
    sharedState,
    (nextState) => {
      store.set(sharedAtom, (prev) => ({
        ...prev,
        [key]:
          typeof nextState === 'function' ? nextState(sharedState) : nextState,
      }));
    },
  ];
};

/**
 * Allocates state in the Jotai store, and **shares** it with other clients
 * in the game.
 *
 * Use it when you want to have a stateful variable in your component
 * that persists not only between renders, but also gets pushed to other
 * clients that observe this UI.
 *
 * This makes creation of observable UIs easier.
 *
 * @param key Key which uniquely identifies this state in the store.
 * @param initialState Initializes your global variable with this value.
 */
export const useSharedState = <T>(
  key: string,
  initialState: T,
): StateWithSetter<T> => {
  const sharedStates = store.get(sharedAtom);
  const sharedState = key in sharedStates ? sharedStates[key] : initialState;

  return [
    sharedState,
    (nextState) => {
      Byond.sendMessage({
        type: 'setSharedState',
        key,
        value:
          JSON.stringify(
            typeof nextState === 'function'
              ? nextState(sharedState)
              : nextState,
          ) || '',
      });
    },
  ];
};
