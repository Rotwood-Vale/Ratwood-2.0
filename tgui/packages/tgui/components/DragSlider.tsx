import {
  type KeyboardEvent,
  type PointerEvent,
  useEffect,
  useState,
} from 'react';
import { Box, ProgressBar, Stack, Tooltip } from 'tgui-core/components';

type DragSliderProps = {
  label: string;
  value: number;
  minValue?: number;
  maxValue?: number;
  /** Values are rounded to a multiple of this. */
  step?: number;
  unit?: string;
  hint?: string;
  /** Every change while the pointer is down, for anything that should follow the drag live. */
  onDrag?: (value: number) => void;
  /** The value to keep: a release, a key press, or a typed number. */
  onChange: (value: number) => void;
};

/**
 * Slider with live pointer dragging and a committed value on release.
 *
 * Supports arrow keys, Page Up/Down, Home, End and direct numeric input.
 */
export const DragSlider = (props: DragSliderProps) => {
  const {
    label,
    value,
    minValue = 0,
    maxValue = 100,
    step = 1,
    unit = '%',
    hint,
    onDrag,
    onChange,
  } = props;
  const [dragValue, setDragValue] = useState<number | null>(null);
  const [pendingValue, setPendingValue] = useState<number | null>(null);
  const displayedValue = dragValue ?? pendingValue ?? value;
  useEffect(() => {
    if (value === pendingValue) setPendingValue(null);
  }, [value, pendingValue]);

  const span = maxValue - minValue || 1;
  const decimals = String(step).split('.')[1]?.length ?? 0;
  const clamp = (next: number) =>
    Math.max(
      minValue,
      Math.min(
        maxValue,
        Number((Math.round(next / step) * step).toFixed(decimals)),
      ),
    );
  const valueAtPointer = (event: PointerEvent<HTMLDivElement>) => {
    const { left, width } = event.currentTarget.getBoundingClientRect();
    return clamp(minValue + ((event.clientX - left) / width) * span);
  };
  const commit = (next: number) => {
    const kept = clamp(next);
    setPendingValue(kept);
    onChange(kept);
  };
  const follow = (next: number) => {
    setDragValue(next);
    onDrag?.(next);
  };
  const onKeyDown = (event: KeyboardEvent<HTMLDivElement>) => {
    const nextValue = {
      ArrowLeft: displayedValue - step,
      ArrowDown: displayedValue - step,
      ArrowRight: displayedValue + step,
      ArrowUp: displayedValue + step,
      PageDown: displayedValue - 10 * step,
      PageUp: displayedValue + 10 * step,
      Home: minValue,
      End: maxValue,
    }[event.key];
    if (nextValue !== undefined) {
      event.preventDefault();
      commit(nextValue);
    }
  };
  const percent = ((displayedValue - minValue) / span) * 100;
  const title = hint ? (
    <Tooltip content={hint} position="right">
      <b>{label}</b>
    </Tooltip>
  ) : (
    <b>{label}</b>
  );

  return (
    <Stack align="center" mb={0.75}>
      <Stack.Item basis="36%" shrink={0}>
        {title}
      </Stack.Item>
      <Stack.Item grow>
        <div
          className="DragSlider Slider"
          role="slider"
          tabIndex={0}
          aria-label={label}
          aria-valuemin={minValue}
          aria-valuemax={maxValue}
          aria-valuenow={displayedValue}
          aria-valuetext={`${displayedValue}${unit}`}
          onKeyDown={onKeyDown}
          onPointerDown={(event) => {
            if (event.button !== 0) return;
            event.preventDefault();
            event.currentTarget.focus();
            event.currentTarget.setPointerCapture(event.pointerId);
            follow(valueAtPointer(event));
          }}
          onPointerMove={(event) => {
            if (event.currentTarget.hasPointerCapture(event.pointerId)) {
              follow(valueAtPointer(event));
            }
          }}
          onPointerUp={(event) => {
            if (!event.currentTarget.hasPointerCapture(event.pointerId)) return;
            commit(valueAtPointer(event));
            setDragValue(null);
            event.currentTarget.releasePointerCapture(event.pointerId);
          }}
          onLostPointerCapture={() => setDragValue(null)}
        >
          <ProgressBar
            value={displayedValue}
            minValue={minValue}
            maxValue={maxValue}
            empty
          />
          <div
            className="Slider__cursorOffset"
            style={{ width: `${percent}%` }}
          >
            <div className="Slider__cursor" />
          </div>
        </div>
      </Stack.Item>
      <Stack.Item shrink={0}>
        <Tooltip
          position="bottom-end"
          content={`Click the number to type a value.`}
        >
          <Box width={5}>
            <input
              key={displayedValue}
              className="Input"
              style={{ width: '3.5rem' }}
              aria-label={`${label} value`}
              inputMode="numeric"
              defaultValue={displayedValue}
              onBlur={(event) => {
                const text = event.currentTarget.value.trim();
                const number = Number(text);
                const typed =
                  text && Number.isFinite(number)
                    ? clamp(number)
                    : displayedValue;
                event.currentTarget.value = String(typed);
                if (typed !== displayedValue) commit(typed);
              }}
              onKeyDown={(event) => {
                if (event.key === 'Escape') {
                  event.currentTarget.value = String(displayedValue);
                }
                if (event.key === 'Enter' || event.key === 'Escape') {
                  event.preventDefault();
                  event.currentTarget.blur();
                }
              }}
            />
            {unit ? ` ${unit}` : null}
          </Box>
        </Tooltip>
      </Stack.Item>
    </Stack>
  );
};
