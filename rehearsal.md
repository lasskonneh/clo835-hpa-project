# Rehearsal plan (10 minutes)

Run twice with a stopwatch.

## Before starting (not timed)
```bash
kind delete cluster --name 102783255-hpa
./bootstrap.sh
```
Terminal A for commands, terminal B: `kubectl get hpa -n 102783255-hpa -w`

| Time | Step |
|------|------|
| 0:00-1:00 | Intro: HPA scales on CPU, quota caps the namespace |
| 1:00-2:30 | Baseline: `kubectl get all,hpa,resourcequota -n 102783255-hpa`, `kubectl top pods -n 102783255-hpa` |
| 2:30-3:00 | Start load: `kubectl apply -f manifests/06-load-job.yaml` |
| 3:00-6:30 | Scale-out and quota collision; explain 4 app pods (800m) + 2 load pods (50m) = 6 pods, 850m |
| 6:30-7:00 | Stop load: `kubectl delete -f manifests/06-load-job.yaml` |
| 7:00-8:30 | Scale-in, 60s stabilization window; fallback: `evidence/09-11` |
| 8:30-10:00 | Wrap-up: repo, commit hash, 2m31s clean-clone bootstrap |

## Likely Q&A
- HPA % is usage divided by the CPU request.
- `--kubelet-insecure-tls`: kind kubelet certs aren't signed for metrics-server (lab only).
- Quota blocks pods at 6 pods / 1000m CPU.
- `<unknown>` at first: metrics-server needs about a minute.
- Probe restarts: the 1s timeout can fail under CPU saturation; raise `timeoutSeconds` in production.
