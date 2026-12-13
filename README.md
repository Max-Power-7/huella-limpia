# Huella Limpia

Reductor de ruido para REAPER. Aprende el fondo de una grabación y lo atenúa por frecuencia, incluso mientras alguien habla. Es un JSFX en EEL2 con una acción opcional en Lua. La versión 0.1.0 usa un algoritmo propio y se inspira en el flujo de captura de impresión de Adobe Audition.

![Panel con el espectro de una señal sintética y su impresión de ruido](docs/panel.png)

## Instalación

En Windows con el perfil estándar de REAPER, ejecuta `instalar.cmd` desde esta carpeta. El instalador copia dos archivos, sin modificar las preferencias ni los atajos. Para una instalación portátil, abre **Options → Show REAPER resource path in explorer/finder** y copia manualmente:

- `HuellaLimpia.jsfx` en `Effects/JPL/`.
- `Capturar impresion de ruido.lua` en `Scripts/JPL/`.

Actualiza el navegador de FX con **F5** o vuelve a abrir REAPER. Busca **Huella Limpia** entre los efectos JS. No requiere compilación ni extensiones.

## Limpiar una toma

**Con una selección, sin reproducir:** en **Actions → Show action list → New action → Load ReaScript**, carga `Scripts/JPL/Capturar impresion de ruido.lua` una sola vez. Puedes asignarle un atajo. Selecciona una única pista y marca en la regla un tramo de ambiente sin voz, idealmente de uno a tres segundos. Ejecuta la acción. Agrega el efecto al principio de la cadena si hace falta y abre el panel. Si ya está en otra posición, muévelo al inicio o usa la captura por reproducción.

**Desde el panel:** agrega el JSFX a la pista. Coloca el cursor antes de un segundo de ambiente sin voz, pulsa **Capturar impresión** y reproduce. La captura termina automáticamente. Si el fondo es más corto, pulsa **Terminar captura** antes de que empiece la voz, después de al menos 0.25 s. El silencio digital no sirve como muestra de ruido.

1. Reproduce la voz. Empieza con **75 %** y **16 dB**: el máximo efectivo es 12 dB donde la curva azul está al 100 %.
2. Compara **Original** y **Procesado**. En **Solo ruido** deberías escuchar principalmente el ambiente. Si distingues palabras, baja la sensibilidad o el porcentaje. Si se pierden las eses, baja los puntos azules de los agudos.
3. Vuelve a **Procesado** antes de exportar. Guarda el proyecto o crea un preset de REAPER para conservar la impresión. Si cambias la frecuencia de muestreo, vuelve a capturar.

El efecto es útil para fondos estables, como ventiladores o siseo. Una voz de fondo, una reverberación o golpes aislados no suelen quedar bien representados por una impresión fija. La latencia es de 2048 muestras (42.7 ms a 48 kHz), compensada en la reproducción; tenla en cuenta si monitoreas en vivo.

## Acerca de

Idea y desarrollo: Jean Paul Luna Flores. Asistencia: OpenCode · GPT-6.3 Astra. [Diseño, validación y pendientes](docs/continuidad.md).
