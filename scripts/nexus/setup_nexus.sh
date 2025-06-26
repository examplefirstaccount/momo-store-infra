#!/bin/bash

mkdir -p nexus-data
sudo chown -R 200:200 nexus-data

sudo ./init-letsencrypt.sh
