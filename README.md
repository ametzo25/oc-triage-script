# oc-triage-script (Problem → Solution)

## The Problem
During an incident on an OpenShift namespace, on-call engineers spend valuable minutes manually running repetitive `oc` commands (`get pods`, `get events`, `get routes`, `logs`, `top`) just to gather context before starting root-cause analysis.

## The Solution
A lightweight, dependency-free **Bash script** (`oc-triage.sh`) that collects the essential health signals of a namespace in one command and writes a timestamped **Markdown report** ready to attach to an incident ticket.

## What It Collects
1. Unhealthy pods (not `Running` or `Completed`)
2. Restart counts and scheduled nodes
3. Last 20 `Warning` events sorted by timestamp
4. Routes and service endpoints
5. Resource quotas and `oc adm top pods` usage
6. Last 30 log lines from failing pods

## Usage
```bash
chmod +x oc-triage.sh
./oc-triage.sh <namespace>
```
