# Resultados de verificación

| Prueba | Ventas | Gerencia |
|---|---|---|
| DHCP y salida a Internet | Obtuvo la IP .10. Gateway .1. Ping por nombre y HTTP/2 200 de example.com | Obtuvo la IP .70. Gateway .65. Ping por nombre y HTTP/2 200 de example.com |
| ITLA por HTTP | Página de bloqueo de FortiGate | Respuesta del sitio con desafío de Cloudflare |
| www.facebook.com por HTTP | Página de bloqueo de FortiGate | HTTP 301 hacia HTTPS |
| YouTube | La prueba del cliente expiró. Application Control registró bloqueo desde 10.21.174.10 | El sitio devolvió HTML |
| Descarga HTTP de handle.exe | Transferencia interrumpida al 81 %. File Filter registró el tipo exe y la acción blocked con BLOQUEAR-EXE | Descarga al 100 % |
| Inspección profunda HTTPS | CA Fortinet_CA_SSL instalada y perfil custom-deep-inspection aplicado. Las sesiones completadas presentaron emisores públicos. Emisión por FortiGate y bloqueo por HTTPS sin verificar | La política de Gerencia usó no-inspection |

La licencia incorporada de 15 días opera con cifrado limitado y excluye la administración por HTTPS. El entorno se administró por HTTP en port3. La limitación de cifrado es una explicación probable del resultado de la inspección profunda del tráfico de Ventas. La causa específica quedó sin confirmar.

[Documentación de Fortinet sobre la licencia de evaluación](https://docs.fortinet.com/document/fortigate-private-cloud/7.0.0/vmware-nsx-t-administration-guide/992179/evaluation-licenses)
