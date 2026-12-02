# Direccionamiento final

| Equipo o interfaz | Red o VLAN | Dirección | Asignación o función |
|---|---|---|---|
| FGT-2174, VLAN10-VENTAS | 10.21.174.0/26 | 10.21.174.1/26 | Gateway de Ventas |
| VENTAS-2174, ens3 | VLAN 10 | 10.21.174.10/26 | DHCP de 10.21.174.10 a 10.21.174.60 |
| FGT-2174, VLAN20-GERENCIA | 10.21.174.64/26 | 10.21.174.65/26 | Gateway de Gerencia |
| GERENCIA-2174, ens3 | VLAN 20 | 10.21.174.70/26 | DHCP de 10.21.174.70 a 10.21.174.120 |
| FGT-2174, port2 | 192.168.42.0/24 | 192.168.42.109/24 | Concesión DHCP observada en WAN |
| GNS3 NAT1 | 192.168.42.0/24 | 192.168.42.1 | Siguiente salto de la ruta por defecto |
| FGT-2174, port3 | 10.21.74.0/24 | 10.21.74.99/24 | GUI en HTTP, puerto 8080 |
| Windows, VMnet1 | 10.21.74.0/24 | 10.21.74.3/24 | Estación de administración |
| SW-2174, Gi0/0 | VLAN 10 y 20 | — | Trunk 802.1Q hacia port1 |
| SW-2174, Gi0/1 | VLAN 10 | — | Puerto de acceso de Ventas |
| SW-2174, Gi0/2 | VLAN 20 | — | Puerto de acceso de Gerencia |
