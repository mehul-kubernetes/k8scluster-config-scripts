#!/bin/bash
set -e

sudo chmod 400 /home/ubuntu/k8s-cluster-keypair.pem

sudo scp \
    -i /home/ubuntu/k8s-cluster-keypair.pem \
    -o StrictHostKeyChecking=no \
    -o UserKnownHostsFile=/dev/null \
    ubuntu@173.30.1.11:/home/ubuntu/join-workernode-token.sh \
    /home/ubuntu/

sudo bash /home/ubuntu/join-workernode-token.sh