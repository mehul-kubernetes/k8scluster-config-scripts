## On controlplane01

kubectl drain controlplane02 \
  --ignore-daemonsets \
  --delete-emptydir-data

kubectl delete node controlplane02

sudo kubeadm token create --print-join-command

sudo kubeadm init phase upload-certs --upload-certs

 ## Reset controlplane02 

sudo kubeadm reset -f

sudo rm -rf /etc/cni/net.d/*

sudo kubeadm join 173.30.1.10:6443 \
  --token <FRESH_TOKEN> \
  --discovery-token-ca-cert-hash sha256:<CA_HASH> \
  --control-plane \
  --certificate-key <CERTIFICATE_KEY> \
  --apiserver-advertise-address 173.30.1.12

## Aftr Join On ControlPlane01

  sudo crictl exec $(sudo crictl ps --name etcd -q | head -1) etcdctl \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/healthcheck-client.crt \
  --key=/etc/kubernetes/pki/etcd/healthcheck-client.key \
  member list -w table

Expected: two etcd members, controlplane01 and controlplane02.

Port	Protocol	Source
2379	TCP	Control-plane security group
2380	TCP	Control-plane security group
6443	TCP	HAProxy / required API clients
10250	TCP	Required cluster nodes

## Etcd Membership check

sudo crictl --runtime-endpoint unix:///run/containerd/containerd.sock exec \
$(sudo crictl --runtime-endpoint unix:///run/containerd/containerd.sock ps --name etcd -q | head -1) \
etcdctl \
--endpoints=https://127.0.0.1:2379 \
--cacert=/etc/kubernetes/pki/etcd/ca.crt \
--cert=/etc/kubernetes/pki/etcd/healthcheck-client.crt \
--key=/etc/kubernetes/pki/etcd/healthcheck-client.key \
member list -w table

sudo crictl --runtime-endpoint unix:///run/containerd/containerd.sock exec \
$(sudo crictl --runtime-endpoint unix:///run/containerd/containerd.sock ps --name etcd -q | head -1) \
etcdctl \
--endpoints=https://173.30.1.11:2379,https://173.30.1.12:2379,https://173.30.1.13:2379 \
--cacert=/etc/kubernetes/pki/etcd/ca.crt \
--cert=/etc/kubernetes/pki/etcd/healthcheck-client.crt \
--key=/etc/kubernetes/pki/etcd/healthcheck-client.key \
endpoint health