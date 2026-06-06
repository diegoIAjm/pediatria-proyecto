from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from database import get_db
from models.paciente import Paciente
from models.evaluacion import EvaluacionNutricional
from utils.auth import get_current_user
from models.user import Usuario

router = APIRouter(prefix="/dashboard", tags=["Dashboard"])

@router.get("/stats")
def get_stats(db: Session = Depends(get_db), current_user: Usuario = Depends(get_current_user)):
    return {
        "total_pacientes": db.query(Paciente).count(),
        "total_consultas": db.query(EvaluacionNutricional).count(),
        "consultas_pendientes": 0,
    }