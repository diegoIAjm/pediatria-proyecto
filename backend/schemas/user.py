from pydantic import BaseModel, EmailStr
from typing import Optional

class UsuarioCreate(BaseModel):
    nombre: str
    email: EmailStr
    username: str
    password: str
    rol: str

class UsuarioUpdate(BaseModel):
    nombre: Optional[str] = None
    email: Optional[EmailStr] = None
    rol: Optional[str] = None
    activo: Optional[bool] = None

class UsuarioResponse(BaseModel):
    id: int
    nombre: str
    email: str
    username: str
    rol: str
    activo: bool

    class Config:
        from_attributes = True

class LoginRequest(BaseModel):
    usuario: str
    password: str

class TokenResponse(BaseModel):
    token: str
    id: int
    nombre: str
    email: str
    rol: str