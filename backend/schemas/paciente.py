from pydantic import BaseModel
from typing import Optional
from datetime import datetime

class PacienteCreate(BaseModel):
    nombre: str
    edad: int
    diagnostico: Optional[str] = None

class PacienteUpdate(BaseModel):
    nombre: Optional[str] = None
    edad: Optional[int] = None
    diagnostico: Optional[str] = None

class PacienteResponse(BaseModel):
    id: int
    nombre: str
    edad: int
    diagnostico: Optional[str]
    ultima_visita: datetime

    class Config:
        from_attributes = True