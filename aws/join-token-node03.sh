#!/bin/bash
chmod 400 "k8s-cluster-keypair.pem"

scp -i /home/ubuntu/k8s-cluster-keypair.pem \
    ubuntu@173.30.1.10:/home/ubuntu/token.sh \
    /home/ubuntu/

bash /home/ubuntu/token.sh

    

# set -e

# # --------------------------------------------------
# # Generate SSH Key Pair
# # --------------------------------------------------

# sudo chown ubuntu:ubuntu /home/ubuntu
# sudo mkdir -p /home/ubuntu/.ssh
# sudo chown -R ubuntu:ubuntu /home/ubuntu/.ssh
# sudo chmod 700 /home/ubuntu/.ssh

# sudo ssh-keygen -t rsa -b 4096 -N "" \
#     -f /home/ubuntu/.ssh/node03 \
#     -q

# sudo ls -l /home/ubuntu/.ssh/node03*

# # --------------------------------------------------
# # Set SSH Key Permissions
# # --------------------------------------------------

# chmod 600 /home/ubuntu/.ssh/node03
# chmod 644 /home/ubuntu/.ssh/node03.pub

# # --------------------------------------------------
# # Start SSH Agent
# # --------------------------------------------------

# eval "$(ssh-agent -s)"

# ssh-add /home/ubuntu/.ssh/node03

# # --------------------------------------------------
# # Copy Public Key to Master Node
# # --------------------------------------------------

# sudo ssh-copy-id \
#     -i /home/ubuntu/.ssh/node03.pub \
#     -o StrictHostKeyChecking=no \
#     ubuntu@173.30.1.10

# # --------------------------------------------------
# # Copy Kubernetes Join Token Script from Master
# # --------------------------------------------------

# scp -i /home/ubuntu/.ssh/node03 \
#     ubuntu@173.30.1.10:/home/ubuntu/token.sh \
#     /home/ubuntu/

# # --------------------------------------------------
# # Execute Kubernetes Join Token Script
# # --------------------------------------------------

# bash /home/ubuntu/token.sh
