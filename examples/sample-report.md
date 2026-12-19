# OpenShift Triage Report — `middleware-prod`

- **Generated (UTC):** 20261219-221500Z
- **Cluster:** https://api.ocp.example.local:6443
- **User:** ops-engineer

## 1. Unhealthy Pods (not Running or Completed)
```text
NAME                              READY   STATUS             RESTARTS   AGE
middleware-api-7f9b8c6d5-x2k9p    0/1     CrashLoopBackOff   6          18m
```

## 2. Pods with Restarts
```text
NAME                              PHASE     RESTARTS   NODE
middleware-api-7f9b8c6d5-x2k9p    Running   6          worker-02.example.local
middleware-api-7f9b8c6d5-m4n1q    Running   0          worker-01.example.local
```

## 3. Recent Warning Events (last 20)
```text
LAST SEEN   TYPE      REASON      OBJECT                               MESSAGE
2m          Warning   BackOff     pod/middleware-api-7f9b8c6d5-x2k9p   Back-off restarting failed container
5m          Warning   Unhealthy   pod/middleware-api-7f9b8c6d5-x2k9p   Readiness probe failed: HTTP probe failed with statuscode: 503
```

## 4. Routes & Endpoints
```text
NAME             HOST/PORT                                    SERVICES         PORT   TERMINATION
middleware-api   middleware-api.apps.ocp.example.local        middleware-api   8080   edge
---
NAME             ENDPOINTS             AGE
middleware-api   10.128.2.45:8080      12d
```

## 5. Resource Quotas & Top Pods
```text
No resources found in middleware-prod namespace.
---
NAME                              CPU(cores)   MEMORY(bytes)
middleware-api-7f9b8c6d5-m4n1q    42m          218Mi
```

## 6. Logs from Failing Pods (last 30 lines)
### Pod: `middleware-api-7f9b8c6d5-x2k9p`
```text
ERROR: Connection refused to database host db.middleware.svc:5432
```
