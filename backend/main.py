from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
import traceback
from database import engine, Base
from routers import auth, usuarios, pacientes, evaluaciones, dashboard, chat

Base.metadata.create_all(bind=engine)

app = FastAPI(title="Pediatría Ullama API", version="1.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origin_regex="http://localhost:.*",
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
    expose_headers=["*"],
)

app.include_router(auth.router,         prefix="/api")
app.include_router(usuarios.router,     prefix="/api")
app.include_router(pacientes.router,    prefix="/api")
app.include_router(evaluaciones.router, prefix="/api")
app.include_router(dashboard.router,    prefix="/api")
app.include_router(chat.router,         prefix="/api")

@app.get("/")
def root():
    return {"message": "Pediatría Ullama API funcionando"}