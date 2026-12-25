#!/bin/bash
set -e

sudo chmod 400 /home/ubuntu/k8s-cluster-keypair.pem

sudo scp \
    -i /home/ubuntu/k8s-cluster-keypair.pem \
    -o StrictHostKeyChecking=no \
    -o UserKnownHostsFile=/dev/null \
    ubuntu@173.30.1.11:/home/ubuntu/join-controlplane-token.sh \
    /home/ubuntu/

sudo cat <<EOF | sudo tee -a /home/ubuntu/join-controlplane-token.sh
--apiserver-advertise-address 173.30.1.12
EOF

sudo bash /home/ubuntu/join-controlplane-token.sh

sudo mkdir -p $HOME/.kube
sudo cp -i /etc/kubernetes/admin.conf $HOME/.kube/config
sudo chown $(id -u):$(id -g) $HOME/.kube/config