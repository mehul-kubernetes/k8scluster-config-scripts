#!/bin/bash

# --------------------------------------------------
# Generate SSH Key Pair
# --------------------------------------------------

mkdir -p /home/ubuntu/.ssh

chmod 700 /home/ubuntu/.ssh

ssh-keygen -t rsa -N "" \
    -f /home/ubuntu/.ssh/workernode01 \
    -q

# --------------------------------------------------
# Start SSH Agent
# --------------------------------------------------

eval "$(ssh-agent -s)"

ssh-add /home/ubuntu/.ssh/workernode01

# --------------------------------------------------
# Copy Public Key to Master Node
# --------------------------------------------------

ssh-copy-id \
    -i /home/ubuntu/.ssh/workernode01.pub \
    -o StrictHostKeyChecking=no \
    ubuntu@172.30.1.10

# --------------------------------------------------
# Copy Kubernetes Join Token Script from Master
# --------------------------------------------------

scp -o StrictHostKeyChecking=no \
    ubuntu@172.30.1.10:/home/ubuntu/token.sh \
    /home/ubuntu/

# --------------------------------------------------
# Execute Kubernetes Join Token Script
# --------------------------------------------------

bash /home/ubuntu/token.sh