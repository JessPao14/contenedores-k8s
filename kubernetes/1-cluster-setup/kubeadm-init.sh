#!/bin/bash
# Script para inicializar el clúster de Kubernetes con kubeadm
# Proyecto: FinTech Solutions S.A. - Aplicación Segura de Gestión Financiera
# Ambiente: Producción (2 nodos)

set -e

echo "=========================================="
echo "Inicializando Clúster de Kubernetes"
echo "=========================================="

# Paso 1: Verificar requisitos previos
echo "[1/6] Verificando requisitos previos..."
if ! command -v kubeadm &> /dev/null; then
    echo "Error: kubeadm no está instalado"
    exit 1
fi

if ! command -v kubectl &> /dev/null; then
    echo "Error: kubectl no está instalado"
    exit 1
fi

if ! command -v kubelet &> /dev/null; then
    echo "Error: kubelet no está instalado"
    exit 1
fi

# Paso 2: Inicializar el nodo control-plane
echo "[2/6] Inicializando el nodo control-plane..."
# Esta es la configuración base - ajustar según el hardware disponible
kubeadm init \
  --apiserver-advertise-address=0.0.0.0 \
  --pod-network-cidr=10.244.0.0/16 \
  --service-cidr=10.96.0.0/12 \
  --kubernetes-version=stable \
  --ignore-preflight-errors=all \
  > /tmp/kubeadm-init.log 2>&1

echo "Control-plane inicializado correctamente"

# Paso 3: Configurar kubeconfig para el usuario actual
echo "[3/6] Configurando kubeconfig..."
mkdir -p $HOME/.kube
sudo cp -i /etc/kubernetes/admin.conf $HOME/.kube/config
sudo chown $(id -u):$(id -g) $HOME/.kube/config

# Paso 4: Instalar CNI (Flannel)
echo "[4/6] Instalando plugin de red (Flannel)..."
kubectl apply -f https://raw.githubusercontent.com/coreos/flannel/master/Documentation/kube-flannel.yml

# Paso 5: Esperar a que los nodos estén listos
echo "[5/6] Esperando a que los nodos estén listos..."
sleep 30
kubectl wait --for=condition=Ready node --all --timeout=300s || true

# Paso 6: Generar token para unir trabajadores
echo "[6/6] Generando comando de unión para nodos trabajadores..."
KUBEADM_JOIN_CMD=$(kubeadm token create --print-join-command)
echo ""
echo "=========================================="
echo "¡Clúster inicializado correctamente!"
echo "=========================================="
echo ""
echo "Para unir nodos trabajadores, ejecuta el siguiente comando en cada nodo:"
echo "$KUBEADM_JOIN_CMD"
echo ""
echo "Guarda este comando para unir los nodos trabajadores."
echo ""

# Mostrar estado del clúster
echo "Estado del clúster:"
kubectl get nodes
echo ""
kubectl get pods -A
