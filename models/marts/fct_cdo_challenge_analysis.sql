{{
  config(
    materialized='table',
    description='Fact table for CDO Challenge analysis with business metrics'
  )
}}

WITH staging_data AS (
  SELECT * FROM {{ ref('stg_cdo_challenge') }}
),

-- Análisis por columnas (ajustar según las columnas reales del archivo)
analysis_metrics AS (
  SELECT
    -- Agregar aquí las columnas específicas del archivo
    -- Ejemplo genérico:
    COUNT(*) as total_records,
    COUNT(DISTINCT 1) as unique_records, -- Ajustar según columna de ID
    
    -- Metadatos
    MIN(_loaded_at) as first_load_time,
    MAX(_loaded_at) as last_load_time,
    
    -- Calidad de datos
    SUM(CASE WHEN _data_quality_status = 'VALID' THEN 1 ELSE 0 END) as valid_records,
    SUM(CASE WHEN _data_quality_status = 'EMPTY' THEN 1 ELSE 0 END) as empty_records
    
  FROM staging_data
)

SELECT 
  *,
  -- Calcular porcentaje de calidad
  ROUND((valid_records / total_records) * 100, 2) as data_quality_percentage,
  
  -- Timestamp de análisis
  CURRENT_TIMESTAMP() as analysis_timestamp
  
FROM analysis_metrics
