#!/bin/bash

sudo apt-get update -y
sudo apt install git nano wireguard-tools net-tools --no-install-recommends -y

git clone https://github.com/WGDashboard/WGDashboard.git
cd ./WGDashboard/src || exit
chmod +x ./wgd.sh
sudo ./wgd.sh install

if ! grep -q "net.ipv4.ip_forward=1" /etc/sysctl.conf; then
    echo "net.ipv4.ip_forward=1" | sudo tee -a /etc/sysctl.conf
    sudo sysctl -p
fi

WGD_PATH=$(pwd)

sudo tee /etc/systemd/system/wg-dashboard.service << EOF
[Unit]
After=syslog.target network-online.target
Wants=wg-quick.target
ConditionPathIsDirectory=/etc/wireguard

[Service]
Type=forking
# Используем переменную пути, которую вычислили выше
PIDFile=$WGD_PATH/gunicorn.pid
WorkingDirectory=$WGD_PATH
ExecStart=$WGD_PATH/wgd.sh start
ExecStop=$WGD_PATH/wgd.sh stop
ExecReload=$WGD_PATH/wgd.sh restart
TimeoutSec=120
Restart=always

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable wg-dashboard.service
sudo systemctl start wg-dashboard.service

echo "----------------------------------------------"
sudo systemctl status wg-dashboard.service --no-pager
echo "----------------------------------------------"
echo "WGDashboard installed successfully"
