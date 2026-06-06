from sqlalchemy import Column, Integer, String, Float, DateTime, ForeignKey, JSON
from sqlalchemy.sql import func
from database import Base

class EvaluacionNutricional(Base):
    __tablename__ = "evaluaciones_nutricionales"

    id = Column(Integer, primary_key=True, index=True)
    paciente_id = Column(Integer, ForeignKey("pacientes.id"), nullable=True)
    edad = Column(Integer, nullable=False)
    genero = Column(String, nullable=False)
    peso = Column(Float, nullable=False)
    talla = Column(Float, nullable=False)
    imc = Column(Float, nullable=False)
    # Campos de ml
    perimetro_braquial = Column(Float, nullable=True)      
    perimetro_cintura = Column(Float, nullable=True)      
    pliegue_tricipital = Column(Float, nullable=True)     
    circunferencia_muscular_brazo = Column(Float, nullable=True)  
    area_muscular_brazo = Column(Float, nullable=True)    
    area_grasa_brazo = Column(Float, nullable=True)       
    # Resultados estándar    
    resultado_oms = Column(String)
    resultado_frisancho = Column(String)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    creado_por = Column(Integer, ForeignKey("usuarios.id"))