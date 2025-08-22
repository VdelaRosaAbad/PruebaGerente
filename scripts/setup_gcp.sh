#!/bin/bash

# Script para configurar GCP y BigQuery para el proyecto CDO Challenge
# Ejecutar en Google Cloud Shell

set -e

echo "🚀 Configurando GCP para CDO Challenge Pipeline..."

# Variables del proyecto
PROJECT_ID=$(gcloud config get-value project)
REGION="us-central1"
DATASET_NAME="cdo_challenge_raw"
BUCKET_NAME="desafio-deacero-143d30a0-d8f8-4154-b7df-1773cf286d32"

echo "📋 Configuración del proyecto:"
echo "  - Project ID: $PROJECT_ID"
echo "  - Region: $REGION"
echo "  - Dataset: $DATASET_NAME"
echo "  - Source Bucket: $BUCKET_NAME"

# Habilitar APIs necesarias
echo "🔧 Habilitando APIs de GCP..."
gcloud services enable bigquery.googleapis.com
gcloud services enable storage.googleapis.com
gcloud services enable cloudresourcemanager.googleapis.com

# Crear dataset de BigQuery
echo "🗄️  Creando dataset de BigQuery..."
bq mk --location=$REGION --project_id=$PROJECT_ID $DATASET_NAME

# Configurar permisos del dataset
echo "🔐 Configurando permisos del dataset..."
bq update --project_id=$PROJECT_ID \
  --set_label=environment:dev \
  --set_label=project:cdo_challenge \
  $PROJECT_ID:$DATASET_NAME

# Crear tabla externa desde GCS
echo "📊 Creando tabla externa desde GCS..."
bq mk --external_table_definition=CSV:gs://$BUCKET_NAME/cdo_challenge.csv.gz \
  --project_id=$PROJECT_ID \
  $DATASET_NAME.cdo_challenge_external

# Verificar la tabla externa
echo "✅ Verificando tabla externa..."
bq show --project_id=$PROJECT_ID $DATASET_NAME.cdo_challenge_external

# Configurar variables de entorno para dbt
echo "🌍 Configurando variables de entorno..."
echo "export GCP_PROJECT_ID=$PROJECT_ID" >> ~/.bashrc
echo "export BQ_DATASET=$DATASET_NAME" >> ~/.bashrc
echo "export GCP_LOCATION=$REGION" >> ~/.bashrc

echo ""
echo "🎉 Configuración completada exitosamente!"
echo ""
echo "📋 Próximos pasos:"
echo "1. Recargar variables de entorno: source ~/.bashrc"
echo "2. Instalar dbt: pip install dbt-bigquery"
echo "3. Ejecutar: dbt deps"
echo "4. Ejecutar: dbt run"
echo ""
echo "🔍 Para verificar la conexión:"
echo "bq query --use_legacy_sql=false 'SELECT COUNT(*) FROM \`$PROJECT_ID.$DATASET_NAME.cdo_challenge_external\`'"
