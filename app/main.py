from fastapi import FastAPI

from app.api.routers.transactions import router as transactions_router
from app.api.routers.users import router as users_router
from app.api.routers.authentication import router as authentication_router



app = FastAPI()
app.include_router(users_router)
app.include_router(transactions_router)
app.include_router(authentication_router)
