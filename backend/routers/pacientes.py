from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import List
from database import get_db
from models.paciente import Paciente
from schemas.paciente import PacienteCreate, PacienteUpdate, PacienteResponse
from utils.auth import get_current_user
from models.user import Usuario

router = APIRouter(prefix="/pacientes", tags=["Pacientes"])

@router.get("/", response_model=List[PacienteResponse])
def listar_pacientes(db: Session = Depends(get_db), current_user: Usuario = Depends(get_current_user)):
    return db.query(Paciente).all()

@router.post("/", response_model=PacienteResponse)
def crear_paciente(paciente: PacienteCreate, db: Session = Depends(get_db), current_user: Usuario = Depends(get_current_user)):
    nuevo = Paciente(**paciente.model_dump(), creado_por=current_user.id)
    db.add(nuevo)
    db.commit()
    db.refresh(nuevo)
    return nuevo

@router.put("/{paciente_id}", response_model=PacienteResponse)
def actualizar_paciente(paciente_id: int, datos: PacienteUpdate, db: Session = Depends(get_db), current_user: Usuario = Depends(get_current_user)):
    paciente = db.query(Paciente).filter(Paciente.id == paciente_id).first()
    if not paciente:
        raise HTTPException(status_code=404, detail="Paciente no encontrado")
    for key, value in datos.model_dump(exclude_none=True).items():
        setattr(paciente, key, value)
    db.commit()
    db.refresh(paciente)
    return paciente

@router.delete("/{paciente_id}")
def eliminar_paciente(paciente_id: int, db: Session = Depends(get_db), current_user: Usuario = Depends(get_current_user)):
    paciente = db.query(Paciente).filter(Paciente.id == paciente_id).first()
    if not paciente:
        raise HTTPException(status_code=404, detail="Paciente no encontrado")
    db.delete(paciente)
    db.commit()
    return {"message": "Paciente eliminado"}