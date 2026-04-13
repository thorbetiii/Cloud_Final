#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

NAMESPACE="petclinic"
IMAGE_PREFIX="petclinic"
TAG="%{TAG:-final}"
DOCKERFILE="Dockerfile.service"

SERVICES=(
  "config-server"
  "discovery-server"
  "customers-service"
  "visits-service"
  "vets-service"
  "api-gateway"
)

base_manifests=(
  "k8s/00-namespace.yaml"
  "k8s/07-mysql-secret.yaml"
  "k8s/08-mysql-pvc.yaml"
  "k8s/09-mysql.yaml"
  "k8s/10-networkpolicy-mysql.yaml"
  "k8s/01-config-server.yaml"
  "k8s/02-discovery-server.yaml"
)

core_manifests=(
  "k8s/03-customers-service.yaml"
  "k8s/04-visits-service.yaml"
  "k8s/05-vets-service.yaml"
  "k8s/06-api-gateway.yaml"
)

usage() {
  cat <<EOF
Usage:
  ./run.sh build all
  ./run.sh build <service>
  ./run.sh deploy all
  ./run.sh deploy core
  ./run.sh deploy <service>
  ./run.sh all
  ./run.sh clean
  ./run.sh status

Valid services:
  config-server
  discovery-server
  customers-service
  visits-service
  vets-service
  api-gateway
EOF
}

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "Error: '$1' is not installed or not in PATH."
    exit 1
  }
}

check_requirements() {
  require_cmd docker
  require_cmd kubectl
}

module_for_service() {
  case "$1" in
    config-server) echo "spring-petclinic-config-server" ;;
    discovery-server) echo "spring-petclinic-discovery-server" ;;
    customers-service) echo "spring-petclinic-customers-service" ;;
    visits-service) echo "spring-petclinic-visits-service" ;;
    vets-service) echo "spring-petclinic-vets-service" ;;
    api-gateway) echo "spring-petclinic-api-gateway" ;;
    *)
      echo "Unknown service: $1"
      exit 1
      ;;
  esac
}

manifest_for_service() {
  case "$1" in
    config-server) echo "k8s/01-config-server.yaml" ;;
    discovery-server) echo "k8s/02-discovery-server.yaml" ;;
    customers-service) echo "k8s/03-customers-service.yaml" ;;
    visits-service) echo "k8s/04-visits-service.yaml" ;;
    vets-service) echo "k8s/05-vets-service.yaml" ;;
    api-gateway) echo "k8s/06-api-gateway.yaml" ;;
    *)
      echo "Unknown service: $1"
      exit 1
      ;;
  esac
}

build_service() {
  local service="$1"
  local module
  module="$(module_for_service "$service")"
  local image="${IMAGE_PREFIX}/${service}:${TAG}"

  echo "========================================"
  echo "Building image for $service"
  echo "Module: $module"
  echo "Image : $image"
  echo "========================================"

  docker build \
    -f "$DOCKERFILE" \
    --build-arg MODULE="$module" \
    -t "$image" \
    .
}

build_all() {
  for service in "${SERVICES[@]}"; do
    build_service "$service"
  done
}

apply_manifest() {
  local file="$1"
  echo "Applying $file"
  kubectl apply -f "$file"
}

deploy_base() {
  for file in "${base_manifests[@]}"; do
    apply_manifest "$file"
  done
}

deploy_core() {
  for file in "${core_manifests[@]}"; do
    apply_manifest "$file"
  done
}

deploy_service() {
  local service="$1"
  deploy_base
  apply_manifest "$(manifest_for_service "$service")"
}

deploy_all() {
  deploy_base
  deploy_core
}

delete_manifest() {
  local file="$1"
  echo "Deleting $file"
  kubectl delete -f "$file" --ignore-not-found=true
}

clean_all() {
  for (( idx=${#core_manifests[@]}-1 ; idx>=0 ; idx-- )); do
    delete_manifest "${core_manifests[idx]}"
  done

  for (( idx=${#base_manifests[@]}-1 ; idx>=0 ; idx-- )); do
    delete_manifest "${base_manifests[idx]}"
  done
}

show_status() {
  echo "Namespace: $NAMESPACE"
  kubectl get all -n "$NAMESPACE" || true
}

main() {
  check_requirements

  local command="${1:-}"
  local target="${2:-}"

  case "$command" in
    build)
      case "$target" in
        all)
          build_all
          ;;
        config-server|discovery-server|customers-service|visits-service|vets-service|api-gateway)
          build_service "$target"
          ;;
        *)
          usage
          exit 1
          ;;
      esac
      ;;
    deploy)
      case "$target" in
        all)
          deploy_all
          ;;
        core)
          deploy_base
          deploy_core
          ;;
        config-server|discovery-server|customers-service|visits-service|vets-service|api-gateway)
          deploy_service "$target"
          ;;
        *)
          usage
          exit 1
          ;;
      esac
      ;;
    all)
      build_all
      deploy_all
      ;;
    clean)
      clean_all
      ;;
    status)
      show_status
      ;;
    *)
      usage
      exit 1
      ;;
  esac
}

main "$@"