#!/bin/bash
# Script de despliegue completo de la aplicación FinTech en Kubernetes
# Este script orquesta el despliegue de todos los componentes

set -e

NAMESPACE="fintechapp"
CLUSTER_NAME="fintechapp-cluster"
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )/.." && pwd )"

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Funciones
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Verificar requisitos
check_requirements() {
    log_info "Verificando requisitos..."
    
    if ! command -v kubectl &> /dev/null; then
        log_error "kubectl no está instalado"
        exit 1
    fi
    
    if ! command -v helm &> /dev/null; then
        log_warning "helm no está instalado - algunos componentes opcionales no se instalarán"
    fi
    
    # Verificar conexión al cluster
    if ! kubectl cluster-info &> /dev/null; then
        log_error "No se puede conectar al cluster de Kubernetes"
        exit 1
    fi
    
    log_success "Requisitos verificados"
}

# Crear namespaces
create_namespaces() {
    log_info "Creando namespaces..."
    kubectl apply -f "${SCRIPT_DIR}/kubernetes/2-namespaces/namespaces.yaml"
    log_success "Namespaces creados"
}

# Crear volúmenes de almacenamiento
create_storage() {
    log_info "Creando recursos de almacenamiento..."
    kubectl apply -f "${SCRIPT_DIR}/kubernetes/5-storage/storage.yaml"
    
    # Esperar a que los PV estén disponibles
    log_info "Esperando que los PersistentVolumes estén disponibles..."
    sleep 5
    log_success "Almacenamiento configurado"
}

# Crear secrets y RBAC
create_security() {
    log_info "Creando secrets y configuración de seguridad..."
    kubectl apply -f "${SCRIPT_DIR}/kubernetes/6-security/secrets-rbac.yaml"
    kubectl apply -f "${SCRIPT_DIR}/kubernetes/6-security/pod-security-policy.yaml" || log_warning "Pod Security Policy no pudo ser aplicada (puede requerir permisos especiales)"
    log_success "Configuración de seguridad aplicada"
}

# Crear ConfigMaps
create_configmaps() {
    log_info "Creando ConfigMaps..."
    kubectl apply -f "${SCRIPT_DIR}/kubernetes/3-workloads/configmaps.yaml"
    log_success "ConfigMaps creados"
}

# Desplegar base de datos
deploy_database() {
    log_info "Desplegando base de datos..."
    kubectl apply -f "${SCRIPT_DIR}/kubernetes/3-workloads/database-statefulset.yaml"
    
    log_info "Esperando a que la base de datos esté lista..."
    kubectl wait --for=condition=ready pod -l app=fintechapp,component=database -n ${NAMESPACE} --timeout=300s || true
    sleep 5
    log_success "Base de datos desplegada"
}

# Desplegar aplicación
deploy_application() {
    log_info "Desplegando aplicación..."
    kubectl apply -f "${SCRIPT_DIR}/kubernetes/3-workloads/backend-deployment.yaml"
    kubectl apply -f "${SCRIPT_DIR}/kubernetes/3-workloads/frontend-deployment.yaml"
    
    log_info "Esperando a que los pods de aplicación estén listos..."
    kubectl wait --for=condition=ready pod -l app=fintechapp,component=backend -n ${NAMESPACE} --timeout=300s || true
    kubectl wait --for=condition=ready pod -l app=fintechapp,component=frontend -n ${NAMESPACE} --timeout=300s || true
    log_success "Aplicación desplegada"
}

# Crear servicios
create_services() {
    log_info "Creando servicios..."
    kubectl apply -f "${SCRIPT_DIR}/kubernetes/4-services/services.yaml"
    kubectl apply -f "${SCRIPT_DIR}/kubernetes/4-services/ingress.yaml"
    kubectl apply -f "${SCRIPT_DIR}/kubernetes/4-services/network-policy.yaml"
    log_success "Servicios creados"
}

# Configurar monitoreo
setup_monitoring() {
    log_info "Configurando monitoreo..."
    kubectl apply -f "${SCRIPT_DIR}/kubernetes/7-monitoring/monitoring.yaml" || log_warning "Monitoreo no pudo ser completamente configurado"
    log_success "Monitoreo configurado"
}

# Mostrar estado
show_status() {
    log_info "Estado del despliegue:"
    echo ""
    log_info "Namespaces:"
    kubectl get namespaces
    echo ""
    log_info "Pods en ${NAMESPACE}:"
    kubectl get pods -n ${NAMESPACE}
    echo ""
    log_info "Servicios en ${NAMESPACE}:"
    kubectl get services -n ${NAMESPACE}
    echo ""
    log_info "PersistentVolumeClaims en ${NAMESPACE}:"
    kubectl get pvc -n ${NAMESPACE}
    echo ""
    log_info "Nodos del cluster:"
    kubectl get nodes
}

# Función principal
main() {
    echo ""
    echo "=========================================="
    echo "Despliegue de FinTech en Kubernetes"
    echo "=========================================="
    echo ""
    
    check_requirements
    create_namespaces
    create_storage
    create_security
    create_configmaps
    deploy_database
    deploy_application
    create_services
    setup_monitoring
    
    echo ""
    log_success "¡Despliegue completado!"
    echo ""
    
    show_status
    
    echo ""
    echo "=========================================="
    echo "Próximos pasos:"
    echo "1. Verificar el estado de los pods: kubectl get pods -n ${NAMESPACE}"
    echo "2. Ver logs: kubectl logs -n ${NAMESPACE} -l app=fintechapp"
    echo "3. Acceder a la aplicación: kubectl port-forward -n ${NAMESPACE} svc/frontend-service 3000:80"
    echo "=========================================="
    echo ""
}

main "$@"
