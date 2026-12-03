# CLO835 Project 13: HPA Under Load

This project demonstrates Kubernetes Horizontal Pod Autoscaling (HPA) with a CPU-intensive web application. A BusyBox Job creates load, the HPA responds to CPU usage, and a ResourceQuota limits how many Pods can run.

## Project details

- Student ID: `102783255`
- Namespace: `102783255-hpa`
- kind cluster: `102783255-hpa`
- Application image: `lasskonneh/102783255-burn:v1`
- Cluster: one control-plane node and two worker nodes
- Kubernetes resources are defined with raw YAML manifests.


## Project Overview

For this project, I built a Kubernetes application that demonstrates Horizontal Pod Autoscaling (HPA) on a Kind cluster. The application is a custom Python web server that intentionally uses CPU resources when it receives requests. This allows Kubernetes to detect increased CPU usage and automatically create additional pods when the workload increases.

When the workload is removed, Kubernetes scales the application back down to save resources.

The goal of the project is to demonstrate how Kubernetes can automatically respond to changing demand without manual intervention.

---

## Technologies Used

- Ubuntu 22.04 (WSL2)
- Docker Desktop
- Docker
- Kubernetes
- Kind
- kubectl
- Metrics Server
- Python 3.12
- GitHub

---

## Project Structure

```text
clo835-hpa-project
│
├── app/
│   ├── server.py
│   └── Dockerfile
│
├── manifests/
│
├── evidence/
│
├── kind-config.yaml
│
├── bootstrap.sh
│
└── README.md



## Prerequisites

Install and start Docker, then install `kind` and `kubectl`. Run the following commands from Ubuntu on WSL.

## Start the project

From the repository directory, run:

```bash
./bootstrap.sh
```

The script creates the kind cluster, installs metrics-server, applies the application resources and quota, and waits for the application and CPU metrics.

## Verify the deployment

```bash
kubectl get nodes
kubectl get all -n 102783255-hpa
kubectl get hpa -n 102783255-hpa
kubectl top nodes
kubectl top pods -n 102783255-hpa
```

## Run the load test

Apply the BusyBox load Job:

```bash
kubectl apply -f manifests/06-load-job.yaml
```

Watch the HPA and namespace Pods:

```bash
kubectl get hpa -n 102783255-hpa -w
kubectl get pods -n 102783255-hpa -w
```

The HPA targets 50% CPU utilization, with a minimum of 1 and maximum of 10 application replicas. The application requests `200m` CPU per Pod.

## Demonstrate the quota

The default ResourceQuota allows 6 Pods and `1000m` of CPU requests. The two load Pods count toward the Pod quota. When the namespace reaches its quota, ReplicaSet events show `FailedCreate` with an `exceeded quota` message.

```bash
kubectl describe quota 102783255-quota -n 102783255-hpa
kubectl get events -n 102783255-hpa --sort-by=.lastTimestamp
kubectl describe hpa 102783255-burn-hpa -n 102783255-hpa
```

## Stop the load and observe scale-in

```bash
kubectl delete job 102783255-load -n 102783255-hpa
kubectl get hpa -n 102783255-hpa -w
```

The HPA has a 60-second scale-down stabilization window. After load stops and CPU remains below target, the application scales back toward 1 replica.

## Clean up

Delete the kind cluster when finished:

```bash
kind delete cluster --name 102783255-hpa
```

## Repository layout

- `app/` — CPU-burning web application and Dockerfile
- `manifests/` — Kubernetes namespace, Secret, Deployment, Service, HPA, quota template, load Job, and metrics-server resources
- `evidence/` — captured output from the project demonstration
- `apply-quota.sh` — renders and applies the ResourceQuota
- `bootstrap.sh` — creates and configures the cluster
- `kind-config.yaml` — defines the three-node kind cluster





## Deploying on AWS

See the [AWS deployment guide](aws/README.md).
