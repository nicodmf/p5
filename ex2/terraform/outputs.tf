output "master_ip" {
  description = "IP du master K8s"
  value       = var.master_ip
}

output "worker_ips" {
  description = "IPs des workers K8s"
  value       = var.worker_ips
}

output "ssh_connection_master" {
  description = "Commande SSH pour le master"
  value       = "ssh ${var.ci_user}@${var.master_ip}"
}
