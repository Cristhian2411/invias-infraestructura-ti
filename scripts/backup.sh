#!/bin/bash
FECHA=$(date +%Y%m%d_%H%M%S)
ORIGEN="/opt/invias"
DESTINO="/opt/invias/backups"
LOG="/tmp/invias_backup.log"

echo "INVIAS - Inicio de backup: $FECHA" | tee -a $LOG
mkdir -p $DESTINO

ARCHIVO="$DESTINO/backup_invias_$FECHA.tar.gz"
tar -czf $ARCHIVO --exclude=$DESTINO $ORIGEN 2>> $LOG

if [ $? -eq 0 ]; then
    echo "✓ Backup exitoso: $ARCHIVO" | tee -a $LOG
else
    echo "✗ ERROR en el backup" | tee -a $LOG
fi

cp ~/invias-infra/docker-compose.yml $DESTINO/docker-compose_$FECHA.yml
echo "✓ docker-compose.yml respaldado" | tee -a $LOG
echo "Backup finalizado: $(date)" | tee -a $LOG
