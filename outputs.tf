output "kubeconfig" {
  description = "Path to the Kind cluster kubeconfig (from opentofu-kind)"
  value       = local.kubeconfig
}

output "http_address" {
  description = "ClickHouse HTTP address (in-cluster)"
  value       = "http://clickhouse.clickhouse.svc.cluster.local:8123"
}

output "native_address" {
  description = "ClickHouse native protocol address (in-cluster)"
  value       = "clickhouse.clickhouse.svc.cluster.local:9000"
}

output "connection_uri" {
  description = "ClickHouse HTTP address (via port-forward to localhost:8123)"
  value       = "http://localhost:8123"
}

output "verify" {
  description = "Commands to verify ClickHouse is running"
  value       = <<-EOT
    export KUBECONFIG=${local.kubeconfig}

    kubectl get pods -n clickhouse
    kubectl exec -n clickhouse clickhouse-0 -- clickhouse-client --query "SELECT 1"
    kubectl port-forward -n clickhouse svc/clickhouse 8123:8123
    curl 'http://localhost:8123/?query=SELECT%201'
  EOT
}
