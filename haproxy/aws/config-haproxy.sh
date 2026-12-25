#!/bin/bash

sudo apt update
sudo apt install -y haproxy
sudo cp /etc/haproxy/haproxy.cfg /etc/haproxy/haproxy.cfg.bak

cat <<EOF | sudo tee /etc/haproxy/haproxy.cfg
global
    log /dev/log local0
    log /dev/log local1 notice
    daemon
    maxconn 2000

defaults
    log global
    mode tcp
    option tcplog
    timeout connect 10s
    timeout client 1m
    timeout server 1m

frontend kubernetes-api
    bind 173.30.1.10:6443
    default_backend kubernetes-masters

backend kubernetes-masters
    balance roundrobin
    option tcp-check
    server master1 173.30.1.11:6443 check
    server master2 173.30.1.12:6443 check
    server master3 173.30.1.13:6443 check
EOF

sudo haproxy -c -f /etc/haproxy/haproxy.cfg
sudo systemctl enable --now haproxy
sudo systemctl restart haproxy
sudo systemctl is-active haproxy
sudo ss -lntp | grep 6443

# nc -zv -w 2 173.30.1.11 6443
# nc -zv -w 2 173.30.1.12 6443
# nc -zv -w 2 173.30.1.13 6443
