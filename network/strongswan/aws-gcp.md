# Lab Alternative: Linux strongSwan Gateways

If you don’t have a SonicWALL for testing, you can emulate tunnels using Linux VMs with strongSwan.

Example strongSwan Connection (AWS)
```
conn aws
  keyexchange=ikev2
  left=%defaultroute
  leftid=<onprem-public-ip>
  leftsubnet=10.0.0.0/16
  right=<aws-vpn-endpoint-ip>
  rightsubnet=10.10.0.0/16
  ike=aes256-sha256-modp2048!
  esp=aes256gcm16!
  dpdaction=restart
  dpddelay=30s
  rekey=no
  auto=start
```

Example strongSwan Connection (GCP)
```
conn gcp
  keyexchange=ikev2
  left=%defaultroute
  leftid=<onprem-public-ip>
  leftsubnet=10.0.0.0/16
  right=<gcp-ha-vpn-ip>
  rightsubnet=10.20.0.0/16
  ike=aes256-sha256-modp2048!
  esp=aes256gcm16!
  dpdaction=restart
  dpddelay=30s
  rekey=no
  auto=start
```

Remember to add routes for remote CIDRs and allow/disable NAT accordingly.

