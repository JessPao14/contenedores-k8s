#!/bin/bash
# Script para acceder a los logs de la aplicación

NAMESPACE="fintechapp"

if [ -z "$1" ]; then
    echo "Uso: $0 [backend|frontend|database]"
    exit 1
fi

COMPONENT=$1

case $COMPONENT in
    backend)
        echo "Mostrando logs del backend..."
        kubectl logs -n ${NAMESPACE} -l app=fintechapp,component=backend -f --all-containers=true
        ;;
    frontend)
        echo "Mostrando logs del frontend..."
        kubectl logs -n ${NAMESPACE} -l app=fintechapp,component=frontend -f --all-containers=true
        ;;
    database)
        echo "Mostrando logs de la base de datos..."
        kubectl logs -n ${NAMESPACE} -l app=fintechapp,component=database -f --all-containers=true
        ;;
    *)
        echo "Componente no reconocido: $COMPONENT"
        echo "Opciones: backend, frontend, database"
        exit 1
        ;;
esac
