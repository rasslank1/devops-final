#!/bin/bash
set -e
cd "$(dirname "$0")"

echo "== Starting Minikube =="
minikube status >/dev/null 2>&1 || minikube start --memory=5120mb --cpus=3
kubectl config use-context minikube

echo "== Building webapp image inside Minikube =="
(cd .. && ./mvnw -q clean package -DskipTests && \
 minikube image build -t spring-boot-manual:1 -f Dockerfile.manual .)

echo "== Applying ConfigMap, Secret, PV, PVC =="
kubectl apply -f mysql-configmap.yaml -f mysql-secret.yaml -f pv.yaml -f pvc.yaml

echo "== Applying Deployments and Services =="
kubectl apply -f mysql-deployment.yaml -f mysql-service.yaml
kubectl apply -f jenkins-deployment.yaml -f jenkins-service.yaml
kubectl apply -f nexus-deployment.yaml -f nexus-service.yaml
kubectl apply -f webapp-deployment.yaml -f service.yaml
kubectl apply -f network-policy.yaml

echo "== Waiting for rollouts =="
for d in mysql jenkins nexus webapp; do
  kubectl rollout status deployment/$d --timeout=300s
done

echo "== Checking resources =="
kubectl get configmaps
kubectl get deployments
kubectl get services
kubectl get pv,pvc
kubectl get pods
echo "== All done =="
