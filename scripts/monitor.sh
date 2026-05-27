#!/bin/bash
# ============================================
# monitor.sh - Monitoreo de infraestructura INVIAS
# Administración de TI - Universidad del Quindío
# ============================================

LOG="/var/log/invias_monitor.log"
FECHA=$(date +%Y-%m-%d\ %H:%M:%S)

echo "============================================" | tee -a $LOG
echo "INVIAS - Reporte de monitoreo: $FECHA" | tee -a $LOG
echo "============================================" | tee -a $LOG

# CPU
CPU=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1)
echo "CPU en uso: $CPU%" | tee -a $LOG

# RAM
RAM_TOTAL=$(free -m | awk 'NR==2{print $2}')
RAM_USADO=$(free -m | awk 'NR==2{print $3}')
RAM_LIBRE=$(free -m | awk 'NR==2{print $4}')
echo "RAM: Total=${RAM_TOTAL}MB | Usado=${RAM_USADO}MB | Libre=${RAM_LIBRE}MB" | tee -a $LOG

# Disco
DISCO=$(df -h / | awk 'NR==2{print $5}')
echo "Disco raíz usado: $DISCO" | tee -a $LOG

# RAID
echo "--- Estado RAID ---" | tee -a $LOG
cat /proc/mdstat | grep -E "md0|active" | tee -a $LOG

# LVM
echo "--- Estado LVM ---" | tee -a $LOG
df -h | grep invias | tee -a $LOG

# Contenedores Docker
echo "--- Estado contenedores Docker ---" | tee -a $LOG
docker ps --format "{{.Names}}: {{.Status}}" | tee -a $LOG

# Verificar servicios críticos
echo "--- Servicios críticos ---" | tee -a $LOG
servicios=("ssh" "ufw")
for svc in "${servicios[@]}"; do
    STATUS=$(systemctl is-active $svc 2>/dev/null)
    echo "Servicio $svc: $STATUS" | tee -a $LOG
done

# Conexiones activas
echo "--- Conexiones de red activas ---" | tee -a $LOG
ss -tuln | grep -E "LISTEN" | tee -a $LOG

echo "Monitoreo finalizado: $(date)" | tee -a $LOG
echo "" | tee -a $LOG
