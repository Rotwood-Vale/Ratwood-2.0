/**
 * ### ChatHistory
 * A class to manage a chat history,
 * maintaining a maximum of five messages and supporting navigation,
 * temporary message storage, and query operations.
 */
export class ChatHistory<T = string> {
  private messages: T[] = [];
  private index: number = -1; // Initialize index at -1
  private temp: T | null = null;

  public add(message: T): void {
    this.messages.unshift(message);
    this.index = -1; // Reset index
    if (this.messages.length > 5) {
      this.messages.pop();
    }
  }

  public getIndex(): number {
    return this.index + 1;
  }

  public getOlderMessage(): T | null {
    if (this.messages.length === 0 || this.index >= this.messages.length - 1) {
      return null;
    }
    this.index++;
    return this.messages[this.index];
  }

  public getNewerMessage(): T | null {
    if (this.index <= 0) {
      this.index = -1;
      return null;
    }
    this.index--;
    return this.messages[this.index];
  }

  public isAtLatest(): boolean {
    return this.index === -1;
  }

  public saveTemp(message: T): void {
    this.temp = message;
  }

  public getTemp(): T | null {
    const temp = this.temp;
    this.temp = null;
    return temp;
  }

  public reset(): void {
    this.index = -1;
    this.temp = null;
  }
}
