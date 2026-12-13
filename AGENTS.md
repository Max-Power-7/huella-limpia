# Convenciones

Aplican `../../AGENTS.md` y, si existe, `../../../AGENTS.md`.

- El efecto es JSFX en EEL2. La acción Lua es opcional. Ambos deben funcionar con REAPER sin instalar extensiones ni librerías.
- La marca visible en el navegador se define en `desc:` de `HuellaLimpia.jsfx`. Mantener el nombre del archivo, su ruta `JPL/` y los índices de los parámetros para no romper proyectos ni automatizaciones.
- Al modificar la FFT, revisar el análisis Lua, `@serialize`, el espacio compartido y la compensación de latencia. Conservar la coincidencia entre las dos capturas.
- Probar con audio sintético o autorizado. No agregar grabaciones ni sesiones de prueba al repositorio. En pruebas aisladas de REAPER, configurar explícitamente una ruta VST temporal para evitar que escanee plugins instalados en el equipo.
- Consultar `docs/continuidad.md` para las decisiones y las pruebas de la versión actual.
