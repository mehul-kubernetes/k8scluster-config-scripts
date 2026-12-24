#/bin/sh

yes y | ssh-keygen -t rsa -N "" -f /home/ubuntu/.ssh/node01 > /dev/null

eval "$(ssh-agent -s)"

ssh-add /home/ubuntu/.ssh/node01

apt install sshpass

for ip in "172.30.1.11"; do sshpass -p Admin@123456 ssh-copy-id  -oStrictHostKeyChecking=no "myadmin@172.30.1.10" > /dev/null; done

scp myadmin@172.30.1.10:/home/ubuntu/token.sh /home/ubuntu/

sh /home/ubutnu/token.sh