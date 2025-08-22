#!/bin/bash

# Script rápido para verificar el estado del pipeline CDO Challenge
# Ejecutar después de setup_gcp.sh y run_pipeline.sh

set -e

echo "🔍 Verificación Rápida del Pipeline CDO Challenge..."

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

# Verificar conexión a BigQuery
echo "🔌 Probando conexión a BigQuery..."
bq ls --project_id=$GCP_PROJECT_ID

# Verificar dataset
echo "🗄️  Verificando dataset..."
bq show --project_id=$GCP_PROJECT_ID $DATASET_NAME

# Verificar tabla externa
echo "📊 Verificando tabla externa..."
bq show --project_id=$GCP_PROJECT_ID $DATASET_NAME.cdo_challenge_external

# Contar registros en tabla externa
echo "📈 Contando registros en tabla externa..."
bq query --use_legacy_sql=false --project_id=$GCP_PROJECT_ID \
  "SELECT COUNT(*) as total_records FROM \`$GCP_PROJECT_ID.$DATASET_NAME.cdo_challenge_external\`"

# Verificar modelos de dbt
echo "🔍 Verificando modelos de dbt..."
if [ -d "target" ]; then
    echo "✅ Directorio target encontrado"
    ls -la target/
else
    echo "⚠️  Directorio target no encontrado. Ejecuta: dbt run"
fi

# Verificar estado de dbt
echo "📋 Estado de dbt..."
dbt debug

echo ""
echo "🎉 Verificación completada!"
echo ""
echo "📊 Para análisis detallado:"
echo "bq query --use_legacy_sql=false 'SELECT * FROM \`$GCP_PROJECT_ID.$DATASET_NAME.cdo_challenge_external\` LIMIT 10'"
echo ""
echo "📖 Para documentación:"
echo "dbt docs serve"
