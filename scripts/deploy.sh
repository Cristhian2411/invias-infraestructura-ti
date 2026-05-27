#!/bin/bash
# ============================================
# deploy.sh - Despliegue de servicios INVIAS
# Administración de TI - Universidad del Quindío
# ============================================

LOG="/var/log/invias_deploy.log"
FECHA=$(date +%Y%m%d_%H%M%S)
DIRECTORIO=~/invias-infra

echo "============================================" | tee -a $LOG
echo "INVIAS - Inicio de despliegue: $FECHA" | tee -a $LOG
echo "============================================" | tee -a $LOG

# Verificar que Docker está corriendo
if ! systemctl is-active --quiet docker; then
    echo "ERROR: Docker no está activo. Iniciando..." | tee -a $LOG
    sudo systemctl start docker
fi

# Ir al directorio del proyecto
cd $DIRECTORIO

# Detener contenedores actuales
echo "Deteniendo contenedores actuales..." | tee -a $LOG
docker-compose down | tee -a $LOG

# Reconstruir imágenes
echo "Reconstruyendo imágenes..." | tee -a $LOG
docker-compose build | tee -a $LOG

# Levantar servicios
echo "Levantando servicios..." | tee -a $LOG
docker-compose up -d | tee -a $LOG

# Verificar estado
sleep 5
echo "--- Estado final de contenedores ---" | tee -a $LOG
docker-compose ps | tee -a $LOG

echo "Despliegue finalizado: $(date)" | tee -a $LOG
echo "" | tee -a $LOG
