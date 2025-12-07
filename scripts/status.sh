#!/bin/bash
# Script para monitorear el estado del despliegue

set -e

NAMESPACE="fintechapp"

echo "=========================================="
echo "Estado del Clúster de Kubernetes"
echo "=========================================="
echo ""

echo "Nodos del cluster:"
kubectl get nodes -o wide
echo ""

echo "Pods en el namespace ${NAMESPACE}:"
kubectl get pods -n ${NAMESPACE} -o wide
echo ""

echo "Servicios en el namespace ${NAMESPACE}:"
kubectl get svc -n ${NAMESPACE} -o wide
echo ""

echo "PersistentVolumes:"
kubectl get pv
echo ""

echo "PersistentVolumeClaims en ${NAMESPACE}:"
kubectl get pvc -n ${NAMESPACE}
echo ""

echo "Ingress en ${NAMESPACE}:"
kubectl get ingress -n ${NAMESPACE}
echo ""

echo "ConfigMaps en ${NAMESPACE}:"
kubectl get configmap -n ${NAMESPACE}
echo ""

echo "Secrets en ${NAMESPACE}:"
kubectl get secrets -n ${NAMESPACE}
echo ""

echo "NetworkPolicies en ${NAMESPACE}:"
kubectl get networkpolicies -n ${NAMESPACE}
echo ""

echo "Descripción del StatefulSet (Database):"
kubectl describe statefulset fintechapp-database -n ${NAMESPACE} | head -30
echo ""

echo "Descripción del Deployment (Backend):"
kubectl describe deployment fintechapp-backend -n ${NAMESPACE} | head -30
echo ""

echo "Descripción del Deployment (Frontend):"
kubectl describe deployment fintechapp-frontend -n ${NAMESPACE} | head -30
echo ""

echo "=========================================="
echo "Últimos 20 eventos del cluster:"
echo "=========================================="
kubectl get events -n ${NAMESPACE} --sort-by='.lastTimestamp' | tail -20
