#!/bin/bash
# Script para unir nodos trabajadores al clúster
# Uso: ./worker-join.sh <kubeadm-join-command>

set -e

if [ $# -eq 0 ]; then
    echo "Error: Se requiere el comando de unión de kubeadm"
    echo "Uso: $0 '<kubeadm join command>'"
    exit 1
fi

echo "=========================================="
echo "Uniendo nodo al clúster de Kubernetes"
echo "=========================================="

JOIN_CMD="$@"

echo "[1/2] Ejecutando comando de unión..."
eval $JOIN_CMD

echo "[2/2] Esperando que el nodo esté listo..."
sleep 10

echo ""
echo "=========================================="
echo "¡Nodo unido correctamente al clúster!"
echo "=========================================="
