# Vault for sup3rS3cretMes5age inside the IceStore image: only reachable
# from inside the container, data in the app's data folder.
storage "file" {
  path = "/data/vault"
}

listener "tcp" {
  address     = "127.0.0.1:8200"
  tls_disable = true
}

disable_mlock = true
ui            = false
api_addr      = "http://127.0.0.1:8200"
