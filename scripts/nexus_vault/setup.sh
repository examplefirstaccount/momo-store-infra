#!/bin/bash

sudo mkdir -p /opt/nexus/data
sudo chown -R 200:200 /opt/nexus/data

sudo mkdir -p /opt/vault/{config,file,logs}

sudo cp ./config.hcl /opt/vault/config/config.hcl

sudo ./init-certs.sh
