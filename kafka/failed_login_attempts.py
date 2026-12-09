"""Failed login attempts per user over a sliding 30-minute window, in Redis.

This is the fraud model's login_attempts_last_30min feature. The login route
records each failed attempt and the fraud consumer counts them when it scores a
transaction, so the count is exact at scoring time and nothing waits on Flink.

Each user's attempts are a sorted set scored by timestamp, so "the last 30
minutes" really is a sliding window: old attempts drop out one by one. A plain
INCR counter with an expiry can't do that, because refreshing the expiry on each
failure lets the count grow for as long as failures keep coming.

A successful login deliberately doesn't clear the count: many failures, then a
success, then a large transaction is exactly the pattern the model looks for.
"""
import time
import uuid

WINDOW_SECONDS = 30 * 60


def key(user_id: str) -> str:
    return f"failed_logins:{user_id}"


def record_failed_login(redis_client, user_id: str) -> None:
    """Record one failed attempt. Takes a plain (sync) redis.Redis client,
    because the login route is a regular `def` running in a worker thread."""
    now = time.time()
    k = key(user_id)
    pipe = redis_client.pipeline()
    # The member must be unique per attempt, or two attempts in the same
    # instant would collapse into one.
    pipe.zadd(k, {f"{now}:{uuid.uuid4()}": now})
    pipe.zremrangebyscore(k, 0, now - WINDOW_SECONDS)
    # Lets Redis drop the whole set once a user has had no failures for a window.
    pipe.expire(k, WINDOW_SECONDS)
    pipe.execute()


async def count_failed_logins(redis_client, user_id: str) -> int:
    """Failed attempts in the last 30 minutes. Takes a redis.asyncio client,
    because the fraud consumer runs on an event loop. 0 if there are none."""
    now = time.time()
    return await redis_client.zcount(key(user_id), now - WINDOW_SECONDS, now)
