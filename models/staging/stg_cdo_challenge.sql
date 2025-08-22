{{
  config(
    materialized='view',
    description='Staging model for CDO Challenge raw data from GCS'
  )
}}

WITH source AS (
  SELECT 
    *,
    -- Agregar metadatos de carga
    CURRENT_TIMESTAMP() as _loaded_at,
    '{{ this.name }}' as _source_table
  FROM {{ source('gcs', 'cdo_challenge') }}
)

SELECT 
  *,
  -- Validaciones básicas
  CASE 
    WHEN COUNT(*) OVER() > 0 THEN 'VALID'
    ELSE 'EMPTY'
  END as _data_quality_status
FROM source
