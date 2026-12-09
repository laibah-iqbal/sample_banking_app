import redis
import redis.asyncio

from app.core.config import settings

_options = dict(host=settings.redis_host, port=int(settings.redis_port), decode_responses=True)

async_redis = redis.asyncio.Redis(**_options)
sync_redis = redis.Redis(**_options)