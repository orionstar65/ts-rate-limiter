import { describe, expect, test } from "@jest/globals";
import RateLimiter from "@pryon/rate-limiter/index.js";

describe('RateLimiter limiting execution of logical units', () => {
  test('quota=1 should not block [1]', async () => {
    const limiter = new RateLimiter({ quotaLimit: 1, windowSize: 1000 });
    const start = Date.now();
    await limiter.ok(1);
    const end = Date.now();

    expect(end - start).toBeLessThan(1000);
  });

  test('quota=1 should block [1, 1]', async () => {
    const limiter = new RateLimiter({ quotaLimit: 1, windowSize: 1000 });
    const start = Date.now();
    await Promise.all([ limiter.ok(1), limiter.ok(1) ]);
    const end = Date.now();

    expect(end - start).toBeGreaterThanOrEqual(1000);
  });

  test('quota=1 should block [1, 1], [1]', async () => {
    const limiter = new RateLimiter({ quotaLimit: 1, windowSize: 1000 });

    // Block once
    const start = Date.now();
    await Promise.all([ limiter.ok(1), limiter.ok(1) ]);
    const middle = Date.now();

    // Block twice
    await limiter.ok(1);
    const end = Date.now();

    expect(middle - start).toBeGreaterThanOrEqual(1000);
    expect(end - middle).toBeGreaterThanOrEqual(1000);
    expect(end - start).toBeGreaterThanOrEqual(2000);
  });

  test('quota=1 should block [1, 1, 1]', async () => {
    const limiter = new RateLimiter({ quotaLimit: 1, windowSize: 1000 });

    // Block once
    const start = Date.now();
    await Promise.all([ limiter.ok(1), limiter.ok(1), limiter.ok(1) ]);
    const end = Date.now();

    expect(end - start).toBeGreaterThanOrEqual(2000);
  });

  test('quota=2 should not block [1,1]', async () => {
    const limiter = new RateLimiter({ quotaLimit: 2, windowSize: 1000 });
    const start = Date.now();
    await Promise.all([ limiter.ok(1), limiter.ok(1) ]);
    const end = Date.now();

    expect(end - start).toBeLessThan(1000);
  });

  test('quota=2 should block [1,1,1]', async () => {
    const limiter = new RateLimiter({ quotaLimit: 2, windowSize: 1000 });
    const start = Date.now();
    await Promise.all([ limiter.ok(1), limiter.ok(1), limiter.ok(1) ]);
    const end = Date.now();

    expect(end - start).toBeGreaterThanOrEqual(1000);
  });

  test('quota=2 should block [2,1]', async () => {
    const limiter = new RateLimiter({ quotaLimit: 2, windowSize: 1000 });
    const start = Date.now();
    await Promise.all([ limiter.ok(2), limiter.ok(1) ]);
    const end = Date.now();

    expect(end - start).toBeGreaterThanOrEqual(1000);
  });
});
