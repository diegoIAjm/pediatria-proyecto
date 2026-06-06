# backend/utils/ml_service.py
import os
import joblib
import pandas as pd
import numpy as np
from pathlib import Path

# Ruta base del proyecto
BASE_DIR = Path(__file__).resolve().parent.parent

class MLService:
    def __init__(self):
        # Buscar la carpeta ml_models
        ml_folder = BASE_DIR / "ml_models"
        
        # Verificar que los archivos existen
        modelo_path = ml_folder / "modelo_riesgo_nutricional.pkl"
        scaler_path = ml_folder / "scaler_nutricional.pkl"
        
        if not modelo_path.exists() or not scaler_path.exists():
            print(f"⚠️ Modelo no encontrado en {ml_folder}")
            print(f"   - modelo_riesgo_nutricional.pkl: {modelo_path.exists()}")
            print(f"   - scaler_nutricional.pkl: {scaler_path.exists()}")
            self.modelo = None
            self.scaler = None
            return
        
        print(f"✅ Cargando modelo desde {ml_folder}")
        self.modelo = joblib.load(modelo_path)
        self.scaler = joblib.load(scaler_path)
        print("✅ Modelo y scaler cargados correctamente")
        
        # 14 características que necesita el scaler (en el ORDEN correcto)
        self.feature_names = [
            'IMC', 'Circunferencia_Cintura', 'PB', 'PCT', 'CMB', 'AMB', 'AGB',
            'edad', 'relacion_Cintura_IMC', 'relacion_PB_IMC', 'relacion_AGB_CMB',
            'indice_muscular', 'percentil_IMC', 'percentil_PB'
        ]
        
        self.clases = ['Bajo Riesgo', 'Riesgo Moderado', 'Alto Riesgo']
    
    def calcular_caracteristicas(self, datos: dict) -> dict:
        """Calcula las características derivadas a partir de los datos básicos"""
        
        imc = datos.get('imc', 0)
        edad = datos.get('edad', 0)
        genero = datos.get('genero', 'M')
        
        cintura = datos.get('perimetro_cintura', 0)
        pb = datos.get('perimetro_braquial', 0)
        pct = datos.get('pliegue_tricipital', 0)
        cmb = datos.get('circunferencia_muscular_brazo', 0)
        amb = datos.get('area_muscular_brazo', 0)
        agb = datos.get('area_grasa_brazo', 0)
        
        # Calcular relaciones (evitar división por cero)
        relacion_Cintura_IMC = cintura / imc if imc > 0 else 0
        relacion_PB_IMC = pb / imc if imc > 0 else 0
        relacion_AGB_CMB = agb / (cmb + 0.01) if cmb > 0 else 0
        indice_muscular = amb / (agb + 0.01) if agb > 0 else 0
        
        # Calcular percentiles (USANDO LA MISMA FÓRMULA QUE EN COLAB)
        def calcular_percentil(valor, media_ref=22, std_ref=3):
            if valor <= 0:
                return 50
            z_score = (valor - media_ref) / std_ref
            # Sigmoid para percentil (misma fórmula de Colab)
            percentil = 100 * (1 / (1 + np.exp(-1.7 * z_score)))
            return max(1, min(99, percentil))
        
        percentil_IMC = calcular_percentil(imc)
        percentil_PB = calcular_percentil(pb, 28, 3) if pb > 0 else 50
        
        print(f"📊 Características calculadas:")
        print(f"   IMC: {imc}, Cintura: {cintura}, PB: {pb}")
        print(f"   Relaciones: {relacion_Cintura_IMC:.3f}, {relacion_PB_IMC:.3f}")
        print(f"   Percentiles: IMC={percentil_IMC:.1f}, PB={percentil_PB:.1f}")
        
        return {
            'IMC': imc,
            'Circunferencia_Cintura': cintura,
            'PB': pb,
            'PCT': pct,
            'CMB': cmb,
            'AMB': amb,
            'AGB': agb,
            'edad': edad,
            'relacion_Cintura_IMC': relacion_Cintura_IMC,
            'relacion_PB_IMC': relacion_PB_IMC,
            'relacion_AGB_CMB': relacion_AGB_CMB,
            'indice_muscular': indice_muscular,
            'percentil_IMC': percentil_IMC,
            'percentil_PB': percentil_PB,
            'sexo': genero
        }
    
    def predecir(self, datos: dict):
        """
        Predice el riesgo nutricional a partir de los datos del paciente
        
        Los datos de entrada deben tener:
        - imc (float): Índice de Masa Corporal
        - edad (int): Edad en años
        - genero (str): 'M' o 'F'
        - perimetro_cintura (float): Perímetro de cintura en cm
        - perimetro_braquial (float): Perímetro braquial en cm
        - pliegue_tricipital (float): Pliegue tricipital en mm
        - circunferencia_muscular_brazo (float): Circunferencia muscular del brazo en cm
        - area_muscular_brazo (float): Área muscular del brazo en cm²
        - area_grasa_brazo (float): Área grasa del brazo en cm²
        """
        if self.modelo is None or self.scaler is None:
            return {
                'nivel_riesgo': 'No disponible',
                'codigo_riesgo': -1,
                'probabilidades': {
                    'Bajo Riesgo': 0.0,
                    'Riesgo Moderado': 0.0,
                    'Alto Riesgo': 0.0
                },
                'error': 'Modelo no cargado'
            }
        
        # Calcular características derivadas
        caracteristicas = self.calcular_caracteristicas(datos)
        
        # Crear lista con las 14 características en el ORDEN correcto
        features = [
            caracteristicas['IMC'],
            caracteristicas['Circunferencia_Cintura'],
            caracteristicas['PB'],
            caracteristicas['PCT'],
            caracteristicas['CMB'],
            caracteristicas['AMB'],
            caracteristicas['AGB'],
            caracteristicas['edad'],
            caracteristicas['relacion_Cintura_IMC'],
            caracteristicas['relacion_PB_IMC'],
            caracteristicas['relacion_AGB_CMB'],
            caracteristicas['indice_muscular'],
            caracteristicas['percentil_IMC'],
            caracteristicas['percentil_PB']
        ]
        
        # Convertir a numpy array y escalar
        features_array = np.array(features).reshape(1, -1)
        scaled = self.scaler.transform(features_array)
        
        # Codificar sexo (M=0, F=1)
        sexo_cod = 0 if caracteristicas.get('sexo', 'M') == 'M' else 1
        final_input = np.column_stack([scaled, [sexo_cod]])
        
        # Predecir
        prediccion = self.modelo.predict(final_input)[0]
        probabilidades = self.modelo.predict_proba(final_input)[0]
        
        return {
            'nivel_riesgo': self.clases[prediccion],
            'codigo_riesgo': int(prediccion),
            'probabilidades': {
                self.clases[0]: round(probabilidades[0] * 100, 2),
                self.clases[1]: round(probabilidades[1] * 100, 2),
                self.clases[2]: round(probabilidades[2] * 100, 2)
            }
        }

# Instancia global para usar en toda la aplicación
ml_service = MLService()