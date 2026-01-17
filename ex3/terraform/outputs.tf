output "haproxy_info" {
  value = <<-EOT
    HAProxy (Load Balancer):
      IP: ${var.haproxy_ip}
      SSH: ssh ${var.ci_user}@${var.haproxy_ip}
      HTTP: http://${var.haproxy_ip}
  EOT
}

output "nginx_info" {
  value = <<-EOT
    Nginx Servers:
      Nginx-1:
        IP: ${var.nginx_ips[0]}
        SSH: ssh ${var.ci_user}@${var.nginx_ips[0]}
        HTTP: http://${var.nginx_ips[0]}
      Nginx-2:
        IP: ${var.nginx_ips[1]}
        SSH: ssh ${var.ci_user}@${var.nginx_ips[1]}
        HTTP: http://${var.nginx_ips[1]}
  EOT
}

output "urls" {
  value = {
    haproxy = "http://${var.haproxy_ip}"
    nginx_1 = "http://${var.nginx_ips[0]}"
    nginx_2 = "http://${var.nginx_ips[1]}"
  }
}

output "hosts_setup" {
  value = <<-EOT

    Pour ajouter les entrees au fichier /etc/hosts :
      sudo sed -i '/p5ex3/d' /etc/hosts && cat ${abspath(path.module)}/hosts.txt | sudo tee -a /etc/hosts
  EOT
}
