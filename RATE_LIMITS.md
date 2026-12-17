# FloodWait, pausas y reanudación

TGXDown usa Pyrofork/MTProto con una cuenta personal. El flujo de descargas ya distingue FloodWait de errores de red transitorios: espera el tiempo que informa Telegram antes de reanudar, conserva los archivos parciales/posiciones de descarga y no debe tratar FloodWait como un error HTTP. El subsistema de limpieza usa `clean_call` para esperas cortas y detiene lotes ante esperas largas, conservando resultados parciales. Mantener concurrencia moderada en TURBO y monitoreo; no lanzar nuevos trabajos de la misma sesión durante una espera.
