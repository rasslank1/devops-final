# Spring Boot, MySQL, Jenkins and Nexus on Minikube

Repository: https://github.com/rasslank1/devops-final

## Setup
Requires Java 17, Docker, Minikube and kubectl. The script starts Minikube with 5120 MB of memory and 3 CPUs.

    cd k8s_deployment_scripts
    ./deploy.sh

## Images
- mysql:8.4
- jenkins/jenkins:lts-jdk17
- sonatype/nexus3:latest
- spring-boot-manual:1 (built from Dockerfile.manual, base eclipse-temurin:17-jre)

## Apply and verify each file
Run from k8s_deployment_scripts.

| File | Apply | Verify |
|---|---|---|
| mysql-configmap.yaml | kubectl apply -f mysql-configmap.yaml | kubectl get configmap; kubectl describe configmap mysql-config |
| mysql-secret.yaml | kubectl apply -f mysql-secret.yaml | kubectl get secret mysql-secret |
| pv.yaml | kubectl apply -f pv.yaml | kubectl get pv |
| pvc.yaml | kubectl apply -f pvc.yaml | kubectl get pvc |
| mysql-deployment.yaml | kubectl apply -f mysql-deployment.yaml | kubectl rollout status deployment/mysql; kubectl logs deployment/mysql |
| mysql-service.yaml | kubectl apply -f mysql-service.yaml | kubectl get svc mysql-service |
| jenkins-deployment.yaml | kubectl apply -f jenkins-deployment.yaml | kubectl rollout status deployment/jenkins; kubectl get pods |
| jenkins-service.yaml | kubectl apply -f jenkins-service.yaml | kubectl get svc jenkins |
| nexus-deployment.yaml | kubectl apply -f nexus-deployment.yaml | kubectl rollout status deployment/nexus; kubectl get pods |
| nexus-service.yaml | kubectl apply -f nexus-service.yaml | kubectl get svc nexus |
| webapp-deployment.yaml | kubectl apply -f webapp-deployment.yaml | kubectl rollout status deployment/webapp; kubectl logs deployment/webapp |
| service.yaml | kubectl apply -f service.yaml | kubectl get svc webapp-service |
| network-policy.yaml | kubectl apply -f network-policy.yaml | kubectl get networkpolicy |

The webapp image must be built before applying webapp-deployment.yaml (deploy.sh does this). From the project root:

    ./mvnw clean package -DskipTests
    minikube image build -t spring-boot-manual:1 -f Dockerfile.manual .

## URLs
Get the address with `minikube ip`.
- Webapp: http://MINIKUBE_IP:30080 (health: /actuator/health, messages: /api/messages)
- Jenkins: http://MINIKUBE_IP:32000
- Nexus: http://MINIKUBE_IP:32081

## Jenkins pipeline
1. Get the first login password: `kubectl exec deployment/jenkins -- cat /var/jenkins_home/secrets/initialAdminPassword`
2. Add a Maven tool named `3.9.11`.
3. Get the Nexus password: `kubectl exec deployment/nexus -- cat /nexus-data/admin.password`
4. Add a username/password credential in Jenkins with ID `nexus-credentials`.
5. Create a Pipeline job from SCM using this repository, branch `jenkin_nexus_k8s_integration`, script path `Jenkinsfile`.
