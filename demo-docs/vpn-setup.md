# Acme Cloud VPN setup (fictional demo company)

- The VPN is WireGuard on UDP port 51820.
- Ask for access with an IT ticket of type "VPN access". Your manager must approve it.
- MFA is required on every connect.
- Split tunnel is on: only 10.20.0.0/16 goes through the VPN.
- Config files expire after 90 days. Ask for a new one with the same ticket type.
