#!/bin/sh
# IceStore start-up hook for Kubo (run by upstream's container_daemon on
# every start, as the ipfs user, after `ipfs init`).
set -e

# The Web UI at http://<ZimaOS IP>:7070/webui calls the API from that
# address; Kubo answers only localhost origins unless told otherwise.
ipfs config --json API.HTTPHeaders.Access-Control-Allow-Origin '["*"]'
ipfs config --json API.HTTPHeaders.Access-Control-Allow-Methods '["PUT", "POST"]'

# Listen for peers on the published port, so the address Kubo announces works.
ipfs config --json Addresses.Swarm '["/ip4/0.0.0.0/tcp/7072", "/ip6/::/tcp/7072", "/ip4/0.0.0.0/udp/7072/quic-v1", "/ip4/0.0.0.0/udp/7072/quic-v1/webtransport", "/ip6/::/udp/7072/quic-v1", "/ip6/::/udp/7072/quic-v1/webtransport"]'

echo "[icestore] Web UI: http://<your ZimaOS IP>:7070/webui  gateway: port 7071  swarm: port 7072"
