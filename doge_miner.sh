#!/bin/bash

echo "Welcome to the Dogecoin mining script!"

# Configuration for ADAM's Dogecoin Mining (Non-interactive)
doge_address="DOGE:YOUR_DOGE_WALLET_ADDRESS_HERE" # <<< REMPLACER AVEC VOTRE VRAIE ADRESSE DOGE >>>
worker_name="ADAM-DOGE-WARRIOR"
num_cores=$(nproc) # Utilise tous les coeurs disponibles

# Detect architecture
arch=$(uname -m)

# Check if XMRig is already downloaded
if [ ! -d "xmrig" ]; then
    if [ "$arch" = "x86_64" ]; then
        # x64 download and setup
        latest_version=$(curl -s https://api.github.com/repos/xmrig/xmrig/releases | grep -m 1 "tag_name" | cut -d'"' -f4 | cut -d'v' -f2)
        
        if [ -z "$latest_version" ]; then
            latest_version="6.22.2"
            echo "Could not fetch the latest version, using version ${latest_version}"
        else
            echo "Latest version found: ${latest_version}"
        fi
        
        echo "Downloading XMRig version ${latest_version} for x64..."
        wget -q https://github.com/xmrig/xmrig/releases/download/v${latest_version}/xmrig-${latest_version}-linux-static-x64.tar.gz
        if [ $? -ne 0 ]; then
            echo "Failed to download XMRig. Check your internet connection."
            exit 1
        fi
        tar -xzf xmrig-${latest_version}-linux-static-x64.tar.gz
        mv xmrig-${latest_version} xmrig
        rm xmrig-${latest_version}-linux-static-x64.tar.gz
        
    elif [ "$arch" = "aarch64" ]; then
        # ARM64 download and setup
        echo "Downloading XMRig for ARM64..."
        wget -q https://gitlab.com/Kanedias/xmrig-static/-/releases/permalink/latest/downloads/xmrig-aarch64-static
        if [ $? -ne 0 ]; then
            echo "Failed to download XMRig for ARM64. Check your internet connection."
            exit 1
        fi
        mkdir xmrig && mv xmrig-aarch64-static xmrig/xmrig
        chmod +x xmrig/xmrig
    else
        echo "Unsupported architecture: $arch"
        exit 1
    fi
fi

# Run the Dogecoin miner, redirecting all output to the global log file
./xmrig/xmrig \
  -a rx \
  -o stratum+ssl://rx.unmineable.com:443 \
  -u DOGE:${doge_address}.${worker_name} \
  -p x \
  -t ${num_cores} \
  > /home/ichigo/alexandria/ADAM/logs/xmrig_raw.log 2>&1

echo "Mining has started. You can check your earnings at unmineable.com."
