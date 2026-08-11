# ClickHouse on Kind (OpenTofu)

Deploys [ClickHouse](https://clickhouse.com/) in single-node mode onto the Kind cluster created by [opentofu-kind](https://github.com/danielnuriyev/opentofu-kind).

## What it does

- Creates a `clickhouse` namespace on the Kind cluster
- Runs a **single-node** ClickHouse 24.8 server (`clickhouse/clickhouse-server:24.8`)
- Persists data on a per-pod PVC (2 GiB)
- Exposes HTTP on port `8123` and native protocol on port `9000` in-cluster
- Exposes built-in Prometheus metrics on port `9363` via a `ServiceMonitor` (requires [opentofu-monitoring](../opentofu-monitoring))

### Credentials (local dev only)

| Field | Value |
|-------|-------|
| Username | `default` |
| Password | *(none)* |

## Prerequisites

- Kind cluster from [opentofu-kind](https://github.com/danielnuriyev/opentofu-kind) (`../opentofu-kind/.kubeconfig` must exist)
- [opentofu-monitoring](../opentofu-monitoring) — Prometheus Operator (ServiceMonitor CRD)

Deploy monitoring before ClickHouse if you want Prometheus scraping on first apply.

## Deploy

```bash
tofu init
tofu apply
```

## Verify

```bash
export KUBECONFIG=../opentofu-kind/.kubeconfig
kubectl get pods -n clickhouse

kubectl exec -n clickhouse clickhouse-0 -- clickhouse-client --query "SELECT 1"

kubectl port-forward -n clickhouse svc/clickhouse 8123:8123
curl 'http://localhost:8123/?query=SELECT%201'
```

Flink or other in-cluster clients should use:

- HTTP: `http://clickhouse.clickhouse.svc.cluster.local:8123`
- Native: `clickhouse.clickhouse.svc.cluster.local:9000`

## Cleanup

```bash
tofu destroy
```

The Kind cluster is managed separately in `opentofu-kind`.

## Files

| File | Purpose |
|------|---------|
| `main.tf` | ClickHouse deployment via kubectl |
| `clickhouse.yaml` | ClickHouse StatefulSet, Service, and ServiceMonitor |
| `outputs.tf` | Kubeconfig path and verify commands |
