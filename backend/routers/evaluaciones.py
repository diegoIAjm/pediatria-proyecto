from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import List
from database import get_db
from models.evaluacion import EvaluacionNutricional
from schemas.evaluacion import EvaluacionCreate, EvaluacionResponse
from utils.auth import get_current_user
from models.user import Usuario
from utils.ml_service import MLService
import math
import numpy as np

router = APIRouter(prefix="/evaluaciones", tags=["Evaluaciones"])

ml_service = MLService()

def calcular_oms(imc: float) -> str:
    if imc < 18.5: return "Bajo peso"
    elif imc < 25: return "Peso normal"
    elif imc < 30: return "Sobrepeso"
    else: return "Obesidad"

def calcular_frisancho(imc: float) -> str:
    percentil = int(imc * 10)
    categoria = "Por debajo del promedio" if imc < 18.5 else "Normal" if imc < 25 else "Por encima del promedio"
    return f"Percentil {percentil} - {categoria}"

@router.post("/", response_model=EvaluacionResponse)
def crear_evaluacion(
    evaluacion: EvaluacionCreate, 
    db: Session = Depends(get_db), 
    current_user: Usuario = Depends(get_current_user)
):
    talla_m = evaluacion.talla / 100
    imc = round(evaluacion.peso / (talla_m ** 2), 2)
    
    # PREDICCIÓN CON ML
    datos_ml = {
        'imc': imc,
        'edad': evaluacion.edad,
        'genero': evaluacion.genero,
        'perimetro_braquial': evaluacion.perimetro_braquial,
        'perimetro_cintura': evaluacion.perimetro_cintura,
        'pliegue_tricipital': evaluacion.pliegue_tricipital,
        'circunferencia_muscular_brazo': evaluacion.circunferencia_muscular_brazo,
        'area_muscular_brazo': evaluacion.area_muscular_brazo,
        'area_grasa_brazo': evaluacion.area_grasa_brazo
    }
    
    resultado_ml = ml_service.predecir(datos_ml)
    
    # Crea registro en BD
    nueva = EvaluacionNutricional(
        paciente_id=evaluacion.paciente_id,
        edad=evaluacion.edad,
        genero=evaluacion.genero,
        peso=evaluacion.peso,
        talla=evaluacion.talla,
        imc=imc,
        perimetro_braquial=evaluacion.perimetro_braquial,
        perimetro_cintura=evaluacion.perimetro_cintura,
        pliegue_tricipital=evaluacion.pliegue_tricipital,
        circunferencia_muscular_brazo=evaluacion.circunferencia_muscular_brazo,
        area_muscular_brazo=evaluacion.area_muscular_brazo,
        area_grasa_brazo=evaluacion.area_grasa_brazo,
        nivel_riesgo_ml=resultado_ml.get('nivel_riesgo'),
        codigo_riesgo_ml=resultado_ml.get('codigo_riesgo'),
        probabilidades_ml=resultado_ml.get('probabilidades'),
        resultado_oms=calcular_oms(imc),
        resultado_frisancho=calcular_frisancho(imc),
        creado_por=current_user.id
    )
    
    db.add(nueva)
    db.commit()
    db.refresh(nueva)
    return nueva

@router.get("/", response_model=List[EvaluacionResponse])
def listar_evaluaciones(db: Session = Depends(get_db), current_user: Usuario = Depends(get_current_user)):
    return db.query(EvaluacionNutricional).all()

@router.post("/predecir")
def predecir_solo(evaluacion: EvaluacionCreate, current_user: Usuario = Depends(get_current_user)):
    talla_m = evaluacion.talla / 100
    imc = round(evaluacion.peso / (talla_m ** 2), 2)
    
    # Pasar TODOS los datos crudos al ML service (sin calcular nada aquí)
    datos_ml = {
        'peso': evaluacion.peso,
        'talla': evaluacion.talla,
        'imc': imc,  # IMC calculado
        'edad': evaluacion.edad,
        'genero': evaluacion.genero,
        'perimetro_cintura': evaluacion.perimetro_cintura,
        'perimetro_braquial': evaluacion.perimetro_braquial,
        'pliegue_tricipital': evaluacion.pliegue_tricipital,
        'circunferencia_muscular_brazo': evaluacion.circunferencia_muscular_brazo,
        'area_muscular_brazo': evaluacion.area_muscular_brazo,
        'area_grasa_brazo': evaluacion.area_grasa_brazo,
    }
    
    # El ml_service calculará las características derivadas internamente
    resultado_ml = ml_service.predecir(datos_ml)
    
    return {
        "imc": imc,
        "resultado_oms": calcular_oms(imc),
        "resultado_frisancho": calcular_frisancho(imc),
        "prediccion_ml": resultado_ml
    }


@router.get("/paciente/{paciente_id}", response_model=List[EvaluacionResponse])
def get_evaluaciones_by_paciente(
    paciente_id: int, 
    db: Session = Depends(get_db), 
    current_user: Usuario = Depends(get_current_user)
):
    evaluaciones = db.query(EvaluacionNutricional).filter(
        EvaluacionNutricional.paciente_id == paciente_id
    ).order_by(EvaluacionNutricional.created_at.desc()).all()
    
    return [
        EvaluacionResponse(
            id=e.id,
            paciente_id=e.paciente_id,
            edad=e.edad,
            genero=e.genero,
            peso=e.peso,
            talla=e.talla,
            imc=e.imc,
            perimetro_braquial=e.perimetro_braquial,
            perimetro_cintura=e.perimetro_cintura,
            pliegue_tricipital=e.pliegue_tricipital,
            circunferencia_muscular_brazo=e.circunferencia_muscular_brazo,
            area_muscular_brazo=e.area_muscular_brazo,
            area_grasa_brazo=e.area_grasa_brazo,
            resultado_oms=e.resultado_oms,
            resultado_frisancho=e.resultado_frisancho,
            created_at=e.created_at,
            creado_por=e.creado_por,
        )
        for e in evaluaciones
    ]

@router.post("/test-ml")
def test_ml(current_user: Usuario = Depends(get_current_user)):
    """Endpoint de prueba para diagnosticar el modelo ML"""
    
    # Caso 1: Paciente normal (IMC 20)
    datos_normal = {
        'imc': 20.0,
        'edad': 12,
        'genero': 'M',
        'perimetro_cintura': 65,
        'perimetro_braquial': 24,
        'pliegue_tricipital': 12,
        'circunferencia_muscular_brazo': 20,
        'area_muscular_brazo': 32,
        'area_grasa_brazo': 14
    }
    
    # Caso 2: Paciente con sobrepeso (IMC 26)
    datos_sobrepeso = {
        'imc': 26.0,
        'edad': 12,
        'genero': 'M',
        'perimetro_cintura': 80,
        'perimetro_braquial': 28,
        'pliegue_tricipital': 18,
        'circunferencia_muscular_brazo': 22,
        'area_muscular_brazo': 38,
        'area_grasa_brazo': 22
    }
    
    # Calcular características derivadas manualmente para ver qué se está generando
    def calcular_caracteristicas_manual(datos):
        imc = datos['imc']
        cintura = datos.get('perimetro_cintura', 0)
        pb = datos.get('perimetro_braquial', 0)
        edad = datos.get('edad', 0)
        
        relacion_Cintura_IMC = cintura / imc if imc > 0 else 0
        relacion_PB_IMC = pb / imc if imc > 0 else 0
        
        # Percentiles simulados
        def calcular_percentil(valor, media_ref=22, std_ref=3):
            import math
            z_score = (valor - media_ref) / std_ref
            percentil = 100 * (1 / (1 + math.exp(-1.7 * z_score)))
            return max(1, min(99, percentil))
        
        percentil_IMC = calcular_percentil(imc)
        
        return {
            'IMC': imc,
            'Circunferencia_Cintura': cintura,
            'PB': pb,
            'edad': edad,
            'relacion_Cintura_IMC': relacion_Cintura_IMC,
            'relacion_PB_IMC': relacion_PB_IMC,
            'percentil_IMC': percentil_IMC,
            'sexo': datos.get('genero', 'M')
        }
    
    resultado_normal = ml_service.predecir(datos_normal)
    resultado_sobrepeso = ml_service.predecir(datos_sobrepeso)
    
    # También mostrar las características calculadas
    carac_normal = calcular_caracteristicas_manual(datos_normal)
    carac_sobrepeso = calcular_caracteristicas_manual(datos_sobrepeso)
    
    return {
        "paciente_normal": {
            "datos_entrada": datos_normal,
            "caracteristicas_calculadas": carac_normal,
            "prediccion": resultado_normal
        },
        "paciente_sobrepeso": {
            "datos_entrada": datos_sobrepeso,
            "caracteristicas_calculadas": carac_sobrepeso,
            "prediccion": resultado_sobrepeso
        }
    }

@router.post("/predecir-paciente/{paciente_id}")
def predecir_riesgo_paciente(
    paciente_id: int,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user)
):
    # Obtener todas las evaluaciones del paciente
    evaluaciones = db.query(EvaluacionNutricional).filter(
        EvaluacionNutricional.paciente_id == paciente_id
    ).order_by(EvaluacionNutricional.created_at.desc()).all()
    
    if not evaluaciones:
        raise HTTPException(status_code=404, detail="No hay evaluaciones para este paciente")
    
    # Calcular promedios de todas las evaluaciones
    ultima_evaluacion = evaluaciones[0]  # La más reciente
    
    # Calcular tendencia (si hay múltiples evaluaciones)
    resultados_por_evaluacion = []
    for eval in evaluaciones:
        # Preparar datos para el ML
        datos_ml = {
            'imc': eval.imc,
            'edad': eval.edad,
            'genero': eval.genero,
            'perimetro_cintura': eval.perimetro_cintura,
            'perimetro_braquial': eval.perimetro_braquial,
            'pliegue_tricipital': eval.pliegue_tricipital,
            'circunferencia_muscular_brazo': eval.circunferencia_muscular_brazo,
            'area_muscular_brazo': eval.area_muscular_brazo,
            'area_grasa_brazo': eval.area_grasa_brazo,
        }
        resultado = ml_service.predecir(datos_ml)
        resultados_por_evaluacion.append({
            "fecha": eval.created_at,
            "imc": eval.imc,
            "nivel_riesgo": resultado['nivel_riesgo'],
            "codigo_riesgo": resultado['codigo_riesgo']
        })
    
    # Evaluar la evaluación más reciente
    datos_recientes = {
        'imc': ultima_evaluacion.imc,
        'edad': ultima_evaluacion.edad,
        'genero': ultima_evaluacion.genero,
        'perimetro_cintura': ultima_evaluacion.perimetro_cintura,
        'perimetro_braquial': ultima_evaluacion.perimetro_braquial,
        'pliegue_tricipital': ultima_evaluacion.pliegue_tricipital,
        'circunferencia_muscular_brazo': ultima_evaluacion.circunferencia_muscular_brazo,
        'area_muscular_brazo': ultima_evaluacion.area_muscular_brazo,
        'area_grasa_brazo': ultima_evaluacion.area_grasa_brazo,
    }
    resultado_final = ml_service.predecir(datos_recientes)
    
    # Determinar tendencia (si hay al menos 2 evaluaciones)
    tendencia = "Sin datos suficientes"
    if len(evaluaciones) >= 2:
        riesgo_anterior = None
        for eval in evaluaciones:
            datos_ml = {
                'imc': eval.imc,
                'edad': eval.edad,
                'genero': eval.genero,
                'perimetro_cintura': eval.perimetro_cintura,
                'perimetro_braquial': eval.perimetro_braquial,
                'pliegue_tricipital': eval.pliegue_tricipital,
                'circunferencia_muscular_brazo': eval.circunferencia_muscular_brazo,
                'area_muscular_brazo': eval.area_muscular_brazo,
                'area_grasa_brazo': eval.area_grasa_brazo,
            }
            res = ml_service.predecir(datos_ml)
            if riesgo_anterior is None:
                riesgo_anterior = res['codigo_riesgo']
            else:
                if res['codigo_riesgo'] > riesgo_anterior:
                    tendencia = "Empeorando"
                elif res['codigo_riesgo'] < riesgo_anterior:
                    tendencia = "Mejorando"
                else:
                    tendencia = "Estable"
                break
    
    return {
        "paciente_id": paciente_id,
        "total_evaluaciones": len(evaluaciones),
        "ultima_evaluacion": {
            "fecha": ultima_evaluacion.created_at,
            "imc": ultima_evaluacion.imc,
            "resultado_oms": calcular_oms(ultima_evaluacion.imc),
            "resultado_frisancho": calcular_frisancho(ultima_evaluacion.imc)
        },
        "prediccion_actual": resultado_final,
        "tendencia": tendencia,
        "historial_riesgos": resultados_por_evaluacion
    }



@router.post("/diagnostico-modelo")
def diagnostico_modelo(current_user: Usuario = Depends(get_current_user)):
    """Endpoint para diagnosticar qué está haciendo el modelo"""
    
    # Caso 1: Paciente normal (IMC 20.8)
    datos_normal = {
        'imc': 20.8,
        'edad': 12,
        'genero': 'M',
        'perimetro_cintura': 70,
        'perimetro_braquial': 25,
        'pliegue_tricipital': 14,
        'circunferencia_muscular_brazo': 21,
        'area_muscular_brazo': 38,
        'area_grasa_brazo': 16,
    }
    
    # Caso 2: Paciente con sobrepeso (IMC 27)
    datos_sobrepeso = {
        'imc': 27.0,
        'edad': 12,
        'genero': 'M',
        'perimetro_cintura': 85,
        'perimetro_braquial': 28,
        'pliegue_tricipital': 18,
        'circunferencia_muscular_brazo': 22,
        'area_muscular_brazo': 42,
        'area_grasa_brazo': 22,
    }
    
    # Calcular características que genera el ml_service
    carac_normal = ml_service.calcular_caracteristicas(datos_normal)
    carac_sobrepeso = ml_service.calcular_caracteristicas(datos_sobrepeso)
    
    # Predecir
    resultado_normal = ml_service.predecir(datos_normal)
    resultado_sobrepeso = ml_service.predecir(datos_sobrepeso)
    
    return {
        "paciente_normal": {
            "datos_entrada": datos_normal,
            "caracteristicas_calculadas": carac_normal,
            "prediccion": resultado_normal
        },
        "paciente_sobrepeso": {
            "datos_entrada": datos_sobrepeso,
            "caracteristicas_calculadas": carac_sobrepeso,
            "prediccion": resultado_sobrepeso
        },
        "diagnostico": {
            "mensaje": "Si el sobrepeso da 'Bajo Riesgo', el modelo está mal",
            "esperado_normal": "Bajo Riesgo",
            "esperado_sobrepeso": "Riesgo Moderado o Alto Riesgo"
        }
    }