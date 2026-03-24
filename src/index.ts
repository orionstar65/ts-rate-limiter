export interface RateLimiterConfig {
  quotaLimit: number;
  windowSize: number;
}

/**
 * @class RateLimiter @implements the Sliding Window Algorithm
 *
 * @param {number} quotaLimit for the total number of quota allowed in the window.
 * @param {number} windowSize (in milliseconds).
 */
export default class RateLimiter {
  readonly quotaLimit: number; // Number of requests allowed in the sliding window.
  readonly windowSize: number; // Number of milliseconds of past history.
  private window: number[]; // An array of timestamps from previous requests

  constructor({ quotaLimit, windowSize }: RateLimiterConfig) {
    if (quotaLimit < 0 || windowSize < 0)
      throw new Error(
        "ValueError: quotaLimit and windowsSize must be positive nubmers.",
      );

    this.quotaLimit = quotaLimit;
    this.windowSize = windowSize;
    this.window = [];
  }

  /**
   * @property headers
   * @description Get the stand HTTP headers associated with the current
   * state of this `RateLimiter`
   */
  get headers() {
    const reset = this.retryAfter(Date.now());
    return {
      "Retry-After": reset,
      "RateLimit-Limit": this.quotaLimit,
      "RateLimit-Remaining": this.quotaLimit - this.window.length,
      "RateLimit-Reset": reset,
    };
  }

  reset() {
    this.window = [];
  }

  /**
   * @method retryAfter
   * @description The delay we should wait before retrying.
   *
   * @param {number} now timestamp to compare against the window
   */
  retryAfter(now: number): number {
    // When the window is empty there is nothing to wait for.
    if (this.window.length === 0) return 0;

    // Get the timedelta between the earliest request and now.
    const earliest = this.window[0];
    const timedelta = now - earliest;

    // We have to wait the remainder of the windowSize
    const remainder = this.windowSize - timedelta;
    return Math.max(0, remainder);
  }

  /**
   * @method cleanup
   * @description Clean up any requests that have fallen outside the window.
   *
   * @param now timestamp to compare against the window.
   */
  private cleanup(now: number) {
    this.window = this.window.filter((ts) => now - ts < this.windowSize);
  }

  /**
   * @method ok
   * @description Blocks the caller until there is available quota to handle
   * the requests.
   *
   * @param {number} cost of the request against the quota.
   */
  async ok(cost: number) {
    // Until there is enough quota to handle the cost of the request...
    while (true) {
      // Clean-up tokens from the window
      const now = Date.now();
      this.cleanup(now);

      // Use the quota if it's available...
      if (this.window.length + cost <= this.quotaLimit) {
        const tokens = Array(cost).fill(now);
        this.window.push(...tokens);
        return;
      }

      // Else, block for `retryAfter` milliseconds and try again.
      await new Promise((resolve) => setTimeout(resolve, this.retryAfter(now)));
    }
  }
}
