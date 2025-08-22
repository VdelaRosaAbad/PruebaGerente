# 🚀 CDO Challenge Pipeline con dbt + BigQuery

Pipeline completo para procesar y analizar el archivo CSV masivo del desafío Deacero usando **dbt**, **BigQuery** y **Google Cloud Platform**.

## 📊 Información del Archivo

- **URL**: `gs://desafio-deacero-143d30a0-d8f8-4154-b7df-1773cf286d32/cdo_challenge.csv.gz`
- **Tamaño**: 113.33 GB comprimido / ~373 GB descomprimido
- **Registros**: 2,003,599,864
- **Formato**: CSV comprimido con gzip

## 🏗️ Arquitectura del Pipeline

```
GCS (CSV.gz) → BigQuery External Table → dbt Staging → dbt Marts → Análisis
```

## 🚀 Inicio Rápido

### 1. **Clonar el Repositorio**
```bash
git clone <tu-repo-url>
cd cdo_challenge_pipeline
```

### 2. **Configurar GCP (Cloud Shell)**
```bash
# Dar permisos de ejecución
chmod +x scripts/setup_gcp.sh

# Ejecutar configuración automática
./scripts/setup_gcp.sh
```

### 3. **Ejecutar Pipeline**
```bash
# Dar permisos de ejecución
chmod +x scripts/run_pipeline.sh

# Ejecutar pipeline completo
./scripts/run_pipeline.sh
```

## 🔧 Configuración Manual

### **Requisitos Previos**
- Cuenta de Google Cloud Platform
- Proyecto de GCP habilitado
- Google Cloud Shell o CLI local
- Python 3.8+

### **Paso 1: Configurar GCP**
```bash
# Autenticarse
gcloud auth login

# Configurar proyecto
gcloud config set project TU_PROJECT_ID

# Habilitar APIs
gcloud services enable bigquery.googleapis.com
gcloud services enable storage.googleapis.com
```

### **Paso 2: Crear Dataset de BigQuery**
```bash
# Crear dataset
bq mk --location=us-central1 TU_PROJECT_ID:cdo_challenge_raw

# Crear tabla externa
bq mk --external_table_definition=CSV:gs://desafio-deacero-143d30a0-d8f8-4154-b7df-1773cf286d32/cdo_challenge.csv.gz \
  TU_PROJECT_ID:cdo_challenge_raw.cdo_challenge_external
```

### **Paso 3: Instalar dbt**
```bash
pip install dbt-bigquery
```

### **Paso 4: Configurar Variables de Entorno**
```bash
export GCP_PROJECT_ID="TU_PROJECT_ID"
export BQ_DATASET="cdo_challenge_raw"
export GCP_LOCATION="us-central1"
```

## 📁 Estructura del Proyecto

```
cdo_challenge_pipeline/
├── dbt_project.yml          # Configuración principal de dbt
├── profiles.yml             # Configuración de conexión a BigQuery
├── packages.yml             # Dependencias de dbt
├── models/                  # Modelos de datos
│   ├── sources.yml         # Definición de fuentes externas
│   ├── staging/            # Modelos de staging
│   └── marts/              # Modelos de negocio
├── scripts/                 # Scripts de automatización
│   ├── setup_gcp.sh        # Configuración de GCP
│   └── run_pipeline.sh     # Ejecución del pipeline
└── README.md               # Este archivo
```

## 🔄 Flujo de Datos

### **1. Staging (`stg_cdo_challenge`)**
- Carga datos desde GCS
- Agrega metadatos de carga
- Validaciones básicas de calidad

### **2. Marts (`fct_cdo_challenge_analysis`)**
- Métricas de negocio
- Agregaciones por columnas
- Análisis de calidad de datos

## 📊 Consultas de Verificación

### **Verificar Carga de Datos**
```sql
-- Contar registros totales
SELECT COUNT(*) as total_records 
FROM `TU_PROJECT_ID.cdo_challenge_raw.stg_cdo_challenge`

-- Verificar calidad de datos
SELECT 
  _data_quality_status,
  COUNT(*) as count
FROM `TU_PROJECT_ID.cdo_challenge_raw.stg_cdo_challenge`
GROUP BY _data_quality_status
```

### **Análisis de Metadatos**
```sql
-- Ver metadatos de carga
SELECT 
  MIN(_loaded_at) as first_load,
  MAX(_loaded_at) as last_load,
  COUNT(*) as total_records
FROM `TU_PROJECT_ID.cdo_challenge_raw.stg_cdo_challenge`
```

## 🚨 Solución de Problemas

### **Error de Conexión a BigQuery**
```bash
# Verificar autenticación
gcloud auth list

# Verificar proyecto
gcloud config get-value project

# Verificar permisos
gcloud projects describe TU_PROJECT_ID
```

### **Error de dbt**
```bash
# Verificar conexión
dbt debug

# Limpiar cache
dbt clean

# Reinstalar dependencias
dbt deps
```

### **Error de Permisos**
```bash
# Verificar roles de IAM
gcloud projects get-iam-policy TU_PROJECT_ID

# Asignar rol de BigQuery Admin si es necesario
gcloud projects add-iam-policy-binding TU_PROJECT_ID \
  --member="user:TU_EMAIL" \
  --role="roles/bigquery.admin"
```

## 📈 Monitoreo y Logs

### **Ver Logs de dbt**
```bash
# Ver logs en tiempo real
dbt run --full-refresh --verbose

# Ver logs de tests
dbt test --verbose
```

### **Monitorear BigQuery**
```bash
# Ver jobs activos
bq ls --jobs

# Ver uso de cuotas
bq show --quota
```

## 💰 Estimación de Costos

### **BigQuery**
- **Procesamiento**: ~$0.50 USD (por 0.5 TB)
- **Almacenamiento**: ~$0.02 USD/GB/mes
- **Total estimado**: **$1-2 USD**

### **Cloud Shell**
- **Gratis** para uso básico
- **Límites**: 1 GB RAM, 5 GB almacenamiento

## 🔮 Próximos Pasos

### **Análisis Avanzado**
- Implementar tests de calidad personalizados
- Crear dashboards con Looker o Data Studio
- Configurar alertas de calidad de datos

### **Automatización**
- Configurar Cloud Build para CI/CD
- Programar ejecuciones con Cloud Scheduler
- Implementar monitoreo con Cloud Monitoring

### **Escalabilidad**
- Migrar a Cloud Composer (Airflow)
- Implementar particionamiento de datos
- Configurar replicación entre regiones

## 🤝 Contribuciones

1. Fork del repositorio
2. Crear rama para feature (`git checkout -b feature/nueva-funcionalidad`)
3. Commit de cambios (`git commit -am 'Agregar nueva funcionalidad'`)
4. Push a la rama (`git push origin feature/nueva-funcionalidad`)
5. Crear Pull Request

## 📞 Soporte

- **Issues**: Crear issue en GitHub
- **Documentación**: [dbt Documentation](https://docs.getdbt.com/)
- **BigQuery**: [BigQuery Documentation](https://cloud.google.com/bigquery/docs)

## 📄 Licencia

Este proyecto está bajo la licencia MIT. Ver `LICENSE` para más detalles.

---

**¡Happy Data Engineering! 🎉**
