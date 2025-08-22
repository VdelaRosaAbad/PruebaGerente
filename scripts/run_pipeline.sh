#!/bin/bash

# Script para ejecutar el pipeline completo de dbt para CDO Challenge
# Ejecutar después de setup_gcp.sh

set -e

echo "🚀 Ejecutando Pipeline CDO Challenge..."

# Verificar variables de entorno
if [ -z "$GCP_PROJECT_ID" ]; then
    echo "❌ Error: GCP_PROJECT_ID no está configurado"
    echo "Ejecuta: source ~/.bashrc"
    exit 1
fi

echo "📋 Configuración actual:"
echo "  - Project ID: $GCP_PROJECT_ID"
echo "  - Dataset: $BQ_DATASET"
echo "  - Location: $GCP_LOCATION"

# Instalar dependencias de dbt
echo "📦 Instalando dependencias de dbt..."
dbt deps

# Ejecutar tests de conexión
echo "🔍 Probando conexión a BigQuery..."
dbt debug

# Ejecutar el pipeline completo
echo "⚙️  Ejecutando pipeline de dbt..."
dbt run --full-refresh

# Ejecutar tests de calidad
echo "🧪 Ejecutando tests de calidad..."
dbt test

# Generar documentación
echo "📚 Generando documentación..."
dbt docs generate

# Mostrar resumen
echo ""
echo "🎉 Pipeline ejecutado exitosamente!"
echo ""
echo "📊 Para ver los resultados:"
echo "bq query --use_legacy_sql=false 'SELECT COUNT(*) FROM \`$GCP_PROJECT_ID.$BQ_DATASET.stg_cdo_challenge\`'"
echo ""
echo "📈 Para análisis detallado:"
echo "bq query --use_legacy_sql=false 'SELECT * FROM \`$GCP_PROJECT_ID.$BQ_DATASET.fct_cdo_challenge_analysis\` LIMIT 10'"
echo ""
echo "📖 Para ver documentación:"
echo "dbt docs serve"
