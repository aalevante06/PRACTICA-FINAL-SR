<div align="center">

# 🛡️ SR-2174 | Práctica final de Seguridad de Redes
### FortiGate 7.0.9 · Cisco IOSv · GNS3 · Ubuntu

**Luis Ariel Alevante Agramonte** &nbsp; | &nbsp; **Matrícula 2025-2174** &nbsp; | &nbsp; **2 de diciembre de 2026**

**Segmentación por VLAN · Control de navegación, aplicaciones y descargas**

</div>

## Video de demostración

[Ver video de la práctica]([ENLACE_DEL_VIDEO](https://youtu.be/tBMWfJXTYvc))

## 1. Propósito del laboratorio

Implementar en **GNS3** dos redes departamentales con FortiGate como gateway. Ambas VLAN reciben direccionamiento por DHCP y salen a Internet con NAT. La política de Ventas aplica controles de URL, aplicaciones y descargas. La política de Gerencia permite comprobar el comportamiento del mismo tráfico sin esos perfiles.

## 2. Topología de red

**Topología final de GNS3**

![Topología GNS3 con nombre y matrícula](evidencias/00-topologia-gns3.webp)

### Diagrama de conexiones y administración

```mermaid
flowchart TB
    NAT["NAT1 · GNS3 · Internet<br/>Gateway WAN: 192.168.42.1"]
    FGT["FGT-2174 · FortiOS 7.0.9<br/>port1: trunk 802.1Q<br/>port2: 192.168.42.109/24<br/>port3: 10.21.74.99/24"]
    SW["SW-2174 · Cisco IOSv L2"]
    V["VENTAS-2174 · VLAN 10<br/>ens3: 10.21.174.10/26<br/>Gateway: 10.21.174.1"]
    G["GERENCIA-2174 · VLAN 20<br/>ens3: 10.21.174.70/26<br/>Gateway: 10.21.174.65"]
    C["Cloud1 · GNS3 VM<br/>Red de administración"]
    PC["PC Windows · VMnet1<br/>10.21.74.3/24"]

    NAT ---|"nat0 ↔ port2 · WAN"| FGT
    FGT ---|"port1 ↔ Gi0/0 · VLAN 10 y 20"| SW
    SW ---|"Gi0/1 · acceso VLAN 10"| V
    SW ---|"Gi0/2 · acceso VLAN 20"| G
    FGT -.-|"port3 ↔ eth0"| C
    C -.-|"10.21.74.0/24 · GUI HTTP 8080"| PC

    classDef firewall fill:#853a3a,stroke:#f5b1a9,color:#ffffff;
    classDef node fill:#293d35,stroke:#8bc7a5,color:#ffffff;
    classDef cloud fill:#34393f,stroke:#a0adbb,color:#ffffff;
    class FGT firewall;
    class SW,V,G,PC node;
    class NAT,C cloud;
```

Las líneas continuas representan los enlaces de datos. Las punteadas indican el acceso administrativo desde Windows. [Ver diagrama lógico complementario](diagramas/topologia-logica.png)

| Segmento | Red | Gateway | Dirección o rango |
|---|---|---|---|
| Ventas · VLAN 10 | `10.21.174.0/26` | `10.21.174.1` | DHCP `10.21.174.10–10.21.174.60` |
| Gerencia · VLAN 20 | `10.21.174.64/26` | `10.21.174.65` | DHCP `10.21.174.70–10.21.174.120` |
| WAN · port2 | `192.168.42.0/24` | `192.168.42.1` | FortiGate obtuvo `192.168.42.109` por DHCP |
| Gestión · port3 | `10.21.74.0/24` | — | FortiGate `10.21.74.99`, GUI por HTTP en `8080` |

[Ver direccionamiento final por dispositivo e interfaz](configuraciones/direccionamiento-final.md)

## 3. Herramientas y procedimientos

- **GNS3 y GNS3 VM** alojaron el FortiGate, el switch y las dos máquinas Ubuntu.
- **FortiOS y Cisco IOSv** se usaron para configurar interfaces, políticas, VLAN y trunk.
- **Ubuntu, ping y curl** se usaron para verificar conectividad y comparar las respuestas. Un servidor HTTP de Python en la GNS3 VM sirvió el ejecutable de prueba `handle.exe`.

El script reúne las solicitudes HTTP para repetirlas desde cualquiera de las dos VLAN. El argumento del ejecutable se usa mientras el servidor HTTP del laboratorio está activo.

```bash
bash scripts/pruebas-http.sh http://192.168.42.1:8000/handle.exe
```

## 4. Configuración y controles

| Control | Implementación |
|---|---|
| Direccionamiento y segmentación | VLAN 10 y 20 en SW-2174. Trunk 802.1Q por Gi0/0 hacia port1. Gi0/1 y Gi0/2 son los puertos de acceso de Ventas y Gerencia. |
| DHCP y salida | Gateway por VLAN en FortiGate. Ruta por defecto vía 192.168.42.1. NAT con la dirección de port2 en ambas políticas de salida. |
| URL estática | `WEB-VENTAS` con entradas de bloqueo para los dominios y subdominios configurados de ITLA, Facebook e Instagram. |
| Aplicaciones | `APP-VENTAS` bloquea la firma de YouTube. |
| Descargas | `FILE-VENTAS` aplica `BLOQUEAR-EXE` a archivos de tipo `exe` en descargas HTTP. |
| Inspección profunda | `custom-deep-inspection` aplicado en Ventas para HTTPS en 443 y CA `Fortinet_CA_SSL` instalada en el cliente. |

## 5. Resultados de verificación

| Prueba | Ventas | Gerencia |
|---|---|---|
| Internet | Ping por nombre y HTTP/2 200 en example.com | Ping por nombre y HTTP/2 200 en example.com |
| ITLA por HTTP | Aviso de bloqueo de FortiGate | Desafío de Cloudflare |
| Facebook por HTTP | Aviso de bloqueo de FortiGate | HTTP 301 hacia HTTPS |
| YouTube | Bloqueo confirmado en Application Control | Respuesta HTML |
| Descarga de handle.exe por HTTP | Interrupción al 81 %. File Filter registró el bloqueo | Descarga al 100 % |

[Ver informe de resultados](informes/resultados-de-verificacion.md)

## 6. Verificaciones y evidencia funcional

### Hostname, VLAN y conectividad

| Hostname del FortiGate | VLAN y trunk del switch |
|---|---|
| ![Prompt FGT-2174](evidencias/M5-21-hostname-fortigate.webp) | ![VLAN 10 y 20 en SW-2174](evidencias/M5-01-vlans-y-trunk-switch.png) |

| Interfaces y DHCP | Políticas con NAT |
|---|---|
| ![Interfaces, redes y DHCP de FortiGate](evidencias/M5-02-wan-vlans-dhcp-fortigate.webp) | ![Políticas de salida con NAT](evidencias/M5-03-politicas-de-salida-nat.webp) |

| Ruta por defecto | Salida de ambas VLAN |
|---|---|
| ![Ruta por defecto vía port2](evidencias/M5-07-ruta-por-defecto-fortigate.webp) | ![Prueba de acceso desde Ventas y Gerencia](evidencias/M5-06-salida-a-internet-ambas-vlan.webp) |

### Filtro web por URL

![Entradas del filtro estático de Ventas](evidencias/M5-08-filtro-web-estatico-ventas.webp)

| Comparación de ITLA | Comparación de Facebook |
|---|---|
| ![Aviso de bloqueo para ITLA en Ventas y respuesta en Gerencia](evidencias/M5-10-prueba-itla-ventas-gerencia.webp) | ![Aviso de bloqueo para Facebook en Ventas y redirección en Gerencia](evidencias/M5-11-prueba-facebook-ventas-gerencia.webp) |

### Control de aplicaciones y descargas

| Prueba de YouTube | Registro de control de aplicaciones |
|---|---|
| ![YouTube desde ambos departamentos](evidencias/M5-13-prueba-youtube-ventas-gerencia.png) | ![Bloqueo de YouTube desde Ventas](evidencias/M5-12-log-bloqueo-youtube.png) |

| Descarga en Ventas | Descarga en Gerencia |
|---|---|
| ![Transferencia interrumpida en Ventas](evidencias/M5-17-descarga-exe-interrumpida-ventas.webp) | ![Transferencia completa en Gerencia](evidencias/M5-18-descarga-exe-permitida-gerencia.webp) |

| Forward Traffic | File Filter |
|---|---|
| ![La política de Ventas bloqueó la sesión HTTP](evidencias/M5-19-log-utm-bloqueo-descarga-ventas.webp) | ![Bloqueo de handle.exe por la regla BLOQUEAR-EXE](evidencias/M5-20-file-filter-bloqueo-handle-exe.webp) |

### Inspección SSL y CA

| Perfiles de seguridad de Ventas | CA instalada en Ubuntu |
|---|---|
| ![Configuración inicial con deep-inspection](evidencias/M5-15-politica-ventas-perfiles-y-deep-inspection.webp) | ![Ubuntu registró la incorporación de Fortinet_CA_SSL](evidencias/M5-14-ca-fortigate-instalada-ventas.webp) |

La captura de la política muestra `deep-inspection`, el perfil inicial. El [backup final de FortiGate](configuraciones/FGT-2174.conf) registra `custom-deep-inspection` en `VENTAS-INTERNET`.

## 7. Limitación de la prueba HTTPS

La licencia de evaluación de 15 días opera con cifrado limitado y excluye la administración por HTTPS. [Documentación de Fortinet sobre la licencia de evaluación](https://docs.fortinet.com/document/fortigate-private-cloud/7.0.0/vmware-nsx-t-administration-guide/992179/evaluation-licenses)

En Ventas se confirmó la configuración de inspección profunda y la instalación de la CA. Las sesiones HTTPS que completaron la negociación presentaron certificados de Cloudflare o Let’s Encrypt. La emisión de certificados por FortiGate y el bloqueo dentro de HTTPS quedaron sin verificar. El cifrado limitado es la explicación probable de ese resultado (Simplemente Fortinet no firmaba el certificado aunque estuviera ahí, en las pruebas salia que la clave era muy débil para completarse).

## 8. Estructura del repositorio

```text
SR-PRACTICA-FINAL-2174/
├── README.md
├── scripts/
├── informes/
├── configuraciones/
├── diagramas/
└── evidencias/
```

- [Backup de FGT-2174](configuraciones/FGT-2174.conf)
- [Configuración de SW-2174](configuraciones/SW-2174.txt)

## 9. Referencias técnicas

- [Fortinet FortiOS 7.0.9 Administration Guide](https://docs.fortinet.com/document/fortigate/7.0.9/administration-guide)
- [Fortinet Deep Inspection](https://docs.fortinet.com/document/fortigate/7.0.0/administration-guide/122078)
- [Fortinet File Filter](https://docs.fortinet.com/document/fortigate/7.0.4/administration-guide/984084)
- [GitHub Docs: creación de diagramas Mermaid](https://docs.github.com/en/get-started/writing-on-github/working-with-advanced-formatting/creating-diagrams)

---

**Entrega académica · SR-2174 | Práctica final de Seguridad de Redes**
