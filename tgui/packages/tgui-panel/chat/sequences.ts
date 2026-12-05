const RESENDABLE = 5;
const REMEMBERED = 100;

export class SequenceTracker {
  private last: number | null = null;
  private seen = new Set<number>();
  private requested = new Set<number>();

  receive(sequence: unknown): { show: boolean; request: number[] } {
    if (typeof sequence !== 'number') {
      return { show: true, request: [] };
    }
    if (this.seen.has(sequence)) {
      return { show: false, request: [] };
    }
    this.seen.add(sequence);
    this.requested.delete(sequence);

    const request: number[] = [];
    if (this.last === null || sequence > this.last) {
      if (this.last !== null) {
        const from = Math.max(this.last + 1, sequence - RESENDABLE);
        for (let missing = from; missing < sequence; missing++) {
          if (!this.seen.has(missing) && !this.requested.has(missing)) {
            this.requested.add(missing);
            request.push(missing);
          }
        }
      }
      this.last = sequence;
      this.forget();
    }
    return { show: true, request };
  }

  private forget(): void {
    const oldest = (this.last as number) - REMEMBERED;
    for (const sequence of this.seen) {
      if (sequence < oldest) this.seen.delete(sequence);
    }
    for (const sequence of this.requested) {
      if (sequence < oldest) this.requested.delete(sequence);
    }
  }
}
