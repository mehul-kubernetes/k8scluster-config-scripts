sudo kubeadm join 173.30.1.10:6443 \
  --token j149pi.hqwxypxgqg5ez3o1 \
  --discovery-token-ca-cert-hash sha256:17fd1fbb50910f766d09f97af0f326b2e9ab6edc42f5c2f0d34c6ebae84953e0 \
  --control-plane \  
  --certificate-key f2effa0892ee12852d66fa2e472a1a179b6590a4de87686c9f60b5985d537c91 \
  --apiserver-advertise-address 173.30.1.12