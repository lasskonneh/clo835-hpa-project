# Project 13 Demo Runbook

## Before the presentation

Start the cluster before the 10-minute demo; bootstrap took longer than the presentation slot.

Make sure Docker Desktop is running, then check the cluster and app:

```bash
kubectl get nodes
kubectl get pods -n 102783255-hpa
kubectl top pods -n 102783255-hpa
kubectl get hpa -n 102783255-hpa
```

All three nodes and the app Pod should be Ready or Running. CPU metrics should be available.

## 1. Show the application and autoscaler

```bash
kubectl get deployment,service,hpa -n 102783255-hpa
kubectl describe hpa 102783255-burn-hpa -n 102783255-hpa
```

Explain that the HPA targets 50% CPU utilization. It can scale the app from 1 to 10 replicas. CPU utilization is calculated against the container's CPU request.

## 2. Start the load

```bash
kubectl apply -f manifests/06-load-job.yaml
kubectl get pods -n 102783255-hpa
```

The load Job should create two BusyBox Pods. Watch the HPA:

```bash
kubectl get hpa -n 102783255-hpa -w
```

When the replica count starts increasing, press `Ctrl+C` and show the Pods and their CPU usage:

```bash
kubectl get pods -n 102783255-hpa
kubectl top pods -n 102783255-hpa
```

## 3. Show the quota limit

```bash
kubectl describe quota 102783255-quota -n 102783255-hpa
kubectl get events -n 102783255-hpa --sort-by=.lastTimestamp
```

The quota allows 6 Pods in total. The two load Pods count toward that limit, leaving room for up to four app Pods. When the quota is reached, ReplicaSet events report `FailedCreate` and `exceeded quota`.

The HPA can show a desired replica count higher than the number of app Pods that Kubernetes can actually create. The quota is enforcing the cap.

## 4. Stop the load and show scale-in

```bash
kubectl delete job 102783255-load -n 102783255-hpa
kubectl get hpa -n 102783255-hpa -w
```

Wait for the HPA to return to 1 replica, then press `Ctrl+C`. The HPA has a 60-second scale-down stabilization window, so scale-in is not immediate.

Confirm the final state:

```bash
kubectl get deployment 102783255-burn -n 102783255-hpa
kubectl get pods -n 102783255-hpa
kubectl get hpa -n 102783255-hpa
```

## 5. Wrap up

The demo showed the app scaling up under CPU load, the ResourceQuota blocking additional Pods, and the HPA scaling the app back down after the load stopped.

If you need to delete the cluster after the presentation:

```bash
kind delete cluster --name 102783255-hpa
```
