from pydantic import BaseModel
from typing import Optional
from datetime import datetime
from typing import Dict, Any

class EvaluacionCreate(BaseModel):
    paciente_id: Optional[int] = None
    edad: int
    genero: str
    peso: float
    talla: float
    # Campos de ml
    perimetro_braquial: Optional[float] = None          
    perimetro_cintura: Optional[float] = None          
    pliegue_tricipital: Optional[float] = None         
    circunferencia_muscular_brazo: Optional[float] = None  
    area_muscular_brazo: Optional[float] = None        
    area_grasa_brazo: Optional[float] = None           

class EvaluacionResponse(BaseModel):
    id: int
    paciente_id: int
    edad: int
    genero: str
    peso: float
    talla: float
    imc: float
    perimetro_braquial: Optional[float] = None
    perimetro_cintura: Optional[float] = None
    pliegue_tricipital: Optional[float] = None
    circunferencia_muscular_brazo: Optional[float] = None
    area_muscular_brazo: Optional[float] = None
    area_grasa_brazo: Optional[float] = None
    resultado_oms: str
    resultado_frisancho: str
    created_at: datetime
    creado_por: int

    class Config:
        from_attributes = True