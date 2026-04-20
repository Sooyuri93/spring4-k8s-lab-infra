#!/bin/bash
set -e

echo "=== task-manager k8s 배포 시작 ==="

kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/postgres/
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/secret.yaml
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl apply -f k8s/hpa.yaml

echo ""
echo "=== 배포 완료. 상태 확인 ==="
kubectl get all -n task-manager
