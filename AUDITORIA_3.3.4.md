# Informe de auditoría — TGXDown 3.3.4

**Fecha:** 9 de diciembre de 2026  
**Base:** TGXDown_3.3.3.zip  
**Resultado:** se aplicaron correcciones y se generó un paquete actualizado. No se declara ausencia absoluta de errores: algunas comprobaciones requieren Pyrofork real, Windows y una cuenta de Telegram.

## Alcance

Se inventariaron los 19 archivos originales y se revisaron el backend Python, la interfaz HTML/CSS/JavaScript, las dependencias, el archivo de PyInstaller, el script de compilación, la documentación y las pruebas incluidas. Se inspeccionaron las diferencias tras los cambios y se comprobaron sintaxis, referencias a recursos, rutas API, archivos multimedia y el ZIP final.

## Problemas detectados y correcciones

1. **Motor TURBO — aceptación de bloque final incompleto.** Antes se toleraba un bloque final más corto que el tamaño esperado; el archivo podía terminar con tamaño nominal, pero con contenido truncado. Ahora todos los bloques deben coincidir exactamente con el tamaño esperado, se comprueba el número de bloques de cada worker y se verifica el prefijo contiguo antes de finalizar.
2. **Motor TURBO — checkpoint excesivo.** El reloj del checkpoint no se actualizaba después de guardar, lo que podía provocar escrituras del marcador en cada bloque. Ahora se usa reloj monotónico, se actualiza el intervalo y se serializa el guardado entre workers.
3. **Motor TURBO — progreso engañoso.** El porcentaje se calculaba usando el extremo del bloque más adelantado, aunque hubiera huecos anteriores. Ahora el progreso contabiliza los bytes recibidos y el checkpoint avanza solo sobre el prefijo continuo.
4. **Proxy/sesión — cierre abrupto.** Un error de reconexión podía programar `os._exit(1)`. Ahora se devuelve un error a la interfaz, se intenta restaurar el cliente anterior y se evita finalizar el proceso por un fallo recuperable. El cierre tras cerrar sesión explícitamente se mantiene.
5. **Ajustes — rollback.** Se añadió restauración de configuración y de los servicios afectados cuando falla la aplicación o el guardado de ajustes.
6. **Acceso LAN — cambio de puerto.** Cambiar `lan_port` no reiniciaba el listener existente. Ahora se reinicia y, si el puerto nuevo no puede abrirse, se intenta recuperar el puerto anterior.
7. **API — datos malformados.** Se centralizó la lectura de objetos JSON y se añadieron comprobaciones de límites y tipos en selección de archivos, historial, filtros multimedia, miniaturas, IA y ajustes. Las excepciones API se registran y devuelven una respuesta JSON uniforme, en lugar de HTML inesperado.
8. **Tareas asíncronas — excepciones no consumidas.** Las tareas en segundo plano ahora registran las excepciones al finalizar para que no queden como `Task exception was never retrieved`.
9. **Explorador — selecciones entre chats.** Cambiar de chat ahora limpia la selección previa y las respuestas de solicitudes antiguas se descartan si el usuario ya cambió de chat o filtro.
10. **Monitor — fuente Mensajes guardados.** Se normaliza el valor histórico `me` al ID del chat propio en la interfaz y se conserva como valor válido al guardar.
11. **Interfaz — identificador duplicado.** Se renombró el ID de gradiente SVG que colisionaba con un ID del documento.

## Pruebas ejecutadas

- `python -m compileall`: correcto.
- `node --check` para `web/app.js`, `web/fx.js` y `web/sw.js`: correcto.
- Suite `tests/test_pyrofork_download.py`: **22/22 pruebas aprobadas**. Se usó un módulo Pyrogram simulado solo para permitir importar el backend en el entorno aislado; las pruebas de descargas trabajan con un cliente falso y comparan bytes.
- Comprobación de recursos locales HTML/CSS: sin referencias locales rotas.
- Comprobación de rutas API del frontend: todas las rutas estáticas llamadas por `api()` existen en el backend.
- `web/manifest.json`: JSON válido.
- Iconos e imágenes: lectura/verificación correcta con Pillow.
- ZIP final: prueba CRC con `ZipFile.testzip()` y extracción de comprobación.

## Comprobaciones no ejecutadas

- `tests/test_cleanup.py` requiere las clases y tipos TL reales de Pyrofork. Pyrofork no estaba instalado y el entorno no pudo acceder a PyPI para instalarlo; por ello, esa suite no se cuenta como aprobada en esta auditoría.
- No se hizo login ni tráfico real con Telegram; tampoco se probó el flujo Gemini con una clave válida.
- No se compiló ni ejecutó `TGXDown.exe`: el proceso de build está diseñado para Windows y esta auditoría se realizó en Linux.
- No se hizo una prueba visual manual en navegador/WebView ni una prueba de estrés prolongada con transferencias reales.

## Recomendación de validación final en el equipo de uso

Instalar las dependencias indicadas en `requirements.txt`, iniciar el programa con una cuenta de prueba, comprobar Explorer/Monitor, probar una descarga TURBO pequeña y otra grande, cambiar el puerto LAN a uno libre y luego a uno ocupado para comprobar la recuperación, y ejecutar la pestaña Limpieza primero en modo de análisis. No usar acciones destructivas hasta confirmar los resultados.
