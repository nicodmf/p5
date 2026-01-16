[master]
k8s-master ansible_host=${master_ip}

[workers]
%{ for idx, ip in worker_ips ~}
k8s-worker-${idx + 1} ansible_host=${ip}
%{ endfor ~}

[k8s_cluster:children]
master
workers

[k8s_cluster:vars]
ansible_user=${ansible_user}
ansible_python_interpreter=/usr/bin/python3
ansible_ssh_common_args='-o StrictHostKeyChecking=no'
