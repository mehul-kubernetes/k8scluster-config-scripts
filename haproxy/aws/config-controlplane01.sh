#!/bin/bash
set -e

echo "🔷═══════════════════════════════════════════════════════🔷"
echo "☸️  Kubernetes Controlplane01 Setup Started 🚀"
echo "🔷═══════════════════════════════════════════════════════🔷"

# ------------------------------------------------------------------
# Update OS
# ------------------------------------------------------------------
sudo apt-get update -y
sudo apt-get upgrade -y
sudo apt-get install net-tools -y
sudo hostnamectl set-hostname controlplane01
sudo snap install etcd
sudo apt install etcd-client

# ------------------------------------------------------------------
# Disable Swap
# ------------------------------------------------------------------
sudo swapoff -a 
sudo sed -i '/ swap / s/^\(.*\)$/#\1/g' /etc/fstab

# ------------------------------------------------------------------
# Kernel Modules
# ------------------------------------------------------------------
cat <<EOF | sudo tee /etc/modules-load.d/kubernetes.conf
overlay
br_netfilter
EOF

sudo modprobe overlay
sudo modprobe br_netfilter

cat <<EOF | sudo tee /etc/sysctl.d/kubernetes.conf
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
EOF

sudo sysctl --system
sudo apt install -y curl gnupg2 software-properties-common apt-transport-https ca-certificates

# ------------------------------------------------------------------
# Install Containerd
# ------------------------------------------------------------------
sudo mkdir -p /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

sudo echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt-get update -y
sudo apt-get install containerd.io -y

sudo containerd config default | sudo tee /etc/containerd/config.toml >/dev/null 2>&1
sudo sed -i 's/SystemdCgroup \= false/SystemdCgroup \= true/g' /etc/containerd/config.toml

sudo systemctl restart containerd
sudo systemctl enable containerd

# ------------------------------------------------------------------
# Install Kubernetes v1.30
# ------------------------------------------------------------------
sudo apt-get update
sudo apt-get install -y apt-transport-https ca-certificates curl

sudo curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.30/deb/Release.key | sudo gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
sudo echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.30/deb/ /' | sudo tee /etc/apt/sources.list.d/kubernetes.list

sudo apt-get update
sudo apt-get install -y kubelet kubeadm kubectl
sudo apt-mark hold kubelet kubeadm kubectl

sudo systemctl daemon-reload
sudo systemctl start kubelet
sudo systemctl enable kubelet.service

# # ------------------------------------------------------------------
# # Initialize Cluster (Run Only Once)
# # ------------------------------------------------------------------
sudo kubeadm init \
  --control-plane-endpoint "173.30.1.10:6443" \
  --apiserver-advertise-address "173.30.1.11" \
  --pod-network-cidr "10.244.0.0/16" \
  --upload-certs 

# ------------------------------------------------------------------
# Configure kubectl for ROOT
# ------------------------------------------------------------------
sudo mkdir -p $HOME/.kube	
sudo cp /etc/kubernetes/admin.conf $HOME/.kube/config
sudo chown $(id -u):$(id -g) $HOME/.kube/config
kubectl get nodes -o wide
grep 'server:' "$HOME/.kube/config"

# ------------------------------------------------------------------
# Configure kubectl for ubuntu
# ------------------------------------------------------------------
sudo mkdir -p /home/ubuntu/.kube
sudo cp -f /etc/kubernetes/admin.conf /home/ubuntu/.kube/config
sudo chown -R ubuntu:ubuntu /home/ubuntu/.kube
sudo chmod 600 /home/ubuntu/.kube/config

# ------------------------------------------------------------------
# Install Calico Network Plugin
# ------------------------------------------------------------------
sudo kubectl apply -f https://github.com/flannel-io/flannel/releases/latest/download/kube-flannel.yml

# ------------------------------------------------------------------
# Generate Controlplane Node Join Token
# ------------------------------------------------------------------

JOIN_FILE="/home/ubuntu/join-controlplane-token.sh"

JOIN_COMMAND=$(sudo kubeadm token create --print-join-command)

CERTIFICATE_KEY=$(sudo kubeadm init phase upload-certs --upload-certs 2>&1 | grep -E '^[a-f0-9]{64}$' | tail -1)

if [ -z "$CERTIFICATE_KEY" ]; then
    echo "ERROR: Failed to generate certificate key."
    exit 1
fi

sudo tee "$JOIN_FILE" > /dev/null <<EOF
#!/bin/bash
sudo ${JOIN_COMMAND} \
  --control-plane \
  --certificate-key ${CERTIFICATE_KEY} \
EOF

sudo chmod +x "$JOIN_FILE"

echo "Control-plane join command saved successfully:"
cat "$JOIN_FILE"

# ------------------------------------------------------------------
# Generate Worker Node Token
# ------------------------------------------------------------------
sudo kubeadm token create --print-join-command
kubeadm token create --print-join-command > /home/ubuntu/join-workernode-token.sh

echo "🎉═══════════════════════════════════════════════════════🎉"
echo "✅ Kubernetes Controlplane01 Setup Completed Successfully ☸️"
echo "🎉═══════════════════════════════════════════════════════🎉"