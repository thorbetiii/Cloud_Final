# Containerizing and Securing Spring Petclinic Microservices on Kubernetes

## Overview

This project is a streamlined and infrastructure-focused deployment of the open-source **Spring Petclinic Microservices** application.  
Instead of keeping the full upstream system, this version was narrowed down to the most relevant components for a cloud and cloud security final project.

The goal of the project is to demonstrate how a microservice-based system can be:

- containerized with Docker
- deployed on Kubernetes
- connected to a persistent MySQL database
- organized with service discovery and centralized configuration
- hardened with basic Kubernetes security practices

This project focuses more on **deployment, orchestration, and security** than on developing new business features.

---

## Selected Services

The final system includes the following services:

- `config-server`
- `discovery-server`
- `api-gateway`
- `customers-service`
- `visits-service`
- `vets-service`
- `mysql`

Removed from the original upstream project:

- `admin-server`
- `genai-service`
- other non-essential components for this scope

---

## Why This Version Was Built

The original upstream repository contains more modules and optional services.  
For this project, the system was intentionally narrowed down to reduce complexity and keep the focus on:

- Docker image creation
- Kubernetes deployment
- service-to-service communication
- database integration
- self-healing behavior
- basic security hardening

This makes the project easier to understand, easier to deploy, and better aligned with an infrastructure-oriented final project.

---

## Main Contributions

### 1. Repository Slimming
The original multi-module repository was reduced to only the required services.  
The root `pom.xml` was updated so the project only includes the selected modules.

### 2. Unified Docker Build Process
A custom `Dockerfile.service` was created to build multiple services using a single Dockerfile and a build argument (`MODULE`).

This reduces duplication and makes the image build process more consistent.

### 3. Custom Kubernetes Manifests
Instead of relying only on the original project’s development setup, this project uses custom Kubernetes YAML files for:

- namespace creation
- deployments
- services
- secret management
- persistent storage
- MySQL deployment
- network policy

### 4. MySQL Integration
The business services were configured to use MySQL instead of the default lightweight setup.

This includes:
- MySQL deployment
- PVC for persistent storage
- Kubernetes Secret for database credentials
- profile activation with `docker,mysql`
- datasource override using environment variables

### 5. Basic Security Hardening
The deployment also includes several basic security improvements:

- non-root containers via `securityContext`
- `readinessProbe` and `livenessProbe`
- secret-based database password handling
- namespace isolation
- `NetworkPolicy` restricting MySQL access to business services only

---

## Architecture

User traffic enters through:

`api-gateway`

Supporting infrastructure:

- `config-server` for centralized configuration
- `discovery-server` for Eureka-based service registration and discovery

Business services:

- `customers-service`
- `visits-service`
- `vets-service`

Database:

- `mysql`

High-level flow:

1. `config-server` starts first
2. `discovery-server` starts after config is available
3. business services start, load config, register with Eureka, and connect to MySQL
4. `api-gateway` routes incoming requests to the appropriate services

---

## Technologies Used

- Java 17
- Spring Boot / Spring Cloud
- Docker
- Kubernetes (Docker Desktop local cluster)
- MySQL 8
- Eureka Discovery Server
- Spring Cloud Config

---

## Repository Structure

```text
.
├── k8s/
│   ├── 00-namespace.yaml
│   ├── 01-config-server.yaml
│   ├── 02-discovery-server.yaml
│   ├── 03-customers-service.yaml
│   ├── 04-visits-service.yaml
│   ├── 05-vets-service.yaml
│   ├── 06-api-gateway.yaml
│   ├── 07-mysql-secret.yaml
│   ├── 08-mysql-pvc.yaml
│   ├── 09-mysql.yaml
│   └── 10-networkpolicy-mysql.yaml
├── spring-petclinic-api-gateway/
├── spring-petclinic-config-server/
├── spring-petclinic-customers-service/
├── spring-petclinic-discovery-server/
├── spring-petclinic-vets-service/
├── spring-petclinic-visits-service/
├── Dockerfile.service
├── mvnw
├── mvnw.cmd
└── pom.xml

## Verified Features

The following were successfully tested:

- application access through API Gateway
- Find Owners
- Veterinarians
- MySQL-backed data loading
- Eureka service registration
- Kubernetes self-healing by deleting a running pod and observing automatic recreation

## Security Features

This project implements several basic infrastructure security measures:

- Namespace isolation for the project resources
- Kubernetes Secret for MySQL credentials
- securityContext to run containers as non-root
- readinessProbe and livenessProbe
- NetworkPolicy to restrict MySQL access to business services only
- PersistentVolumeClaim for database persistence

These measures are basic but useful to demonstrate infrastructure-aware deployment and security thinking.

## Limitations

This project is intentionally scoped for a final course project, so some production-grade features are not included yet:

- no cloud deployment (local Kubernetes only)
- no CI/CD pipeline
- no Ingress controller
- no HPA/autoscaling
- no Prometheus/Grafana monitoring stack
- no advanced image scanning or admission control

## Demo Highlights

A typical demo includes:

- showing the running pods and services
- accessing the application through api-gateway
- showing service registration in Eureka
- demonstrating MySQL-backed business data
- deleting a pod to demonstrate Kubernetes self-healing

## Project Goal

The main purpose of this work is not to redesign the Petclinic application itself, but to show how an existing open-source microservice system can be:

- simplified
- containerized
- deployed
- secured
- and demonstrated as a cloud-native infrastructure project

## Author Note

This project was adapted from the open-source Spring Petclinic Microservices project and restructured for academic purposes, with a focus on Docker, Kubernetes, infrastructure deployment, and basic cloud security practices.