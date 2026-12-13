# Continuidad · 0.1.0

## Objetivo y alcance

Reducir fondos estables en voces con edición no destructiva. El efecto procesa los dos primeros canales y comparte la ganancia para conservar la posición estéreo. No depende de Adobe, VST3, servicios externos ni una base de datos. El nombre de trabajo es **Huella Limpia** (captura del fondo); otras opciones son **Fondo Cero** (limpieza) y **Voz al Frente** (locución).

## Flujo de la señal

1. `HuellaLimpia.jsfx` declara 2048 muestras de latencia. Dos anillos de entrada alimentan ventanas Hann de 2048 muestras con saltos de 512. La FFT real almacena DC y Nyquist en el primer par.
2. Al capturar en vivo, acumula la potencia media de ambos canales por banda durante aproximadamente un segundo, excluyendo el silencio digital. Al terminar antes, exige unos 0.24 s efectivos por el redondeo a ventanas. Una captura rechazada conserva la impresión anterior.
3. Para cada banda, compara la potencia suavizada y parte del pico instantáneo contra la impresión. Sensibilidad desplaza el umbral en dB. Transición define la anchura de la zona de interpolación. Suavizado establece la memoria temporal en ms. Se promedia la máscara con sus vecinas y se pondera con ocho puntos interpolados en frecuencia logarítmica. Al 75 % de 16 dB el límite es 12 dB.
4. Tras la inversa se normaliza por `3N`: factor `2N` de la FFT real y `1.5` de las ventanas Hann superpuestas. El residuo es el original retrasado menos la señal procesada. Se hace un fundido breve al cambiar de escucha.
5. `@serialize` conserva frecuencia, duración y 1025 potencias en la posición `13 × 2048`. El perfil se omite si la frecuencia actual no coincide, para no aplicar una banda a otra frecuencia. Los controles los guarda REAPER.

## Captura de la selección

`Capturar impresion de ruido.lua` lee el audio previo a los efectos de una pista con `CreateTrackAudioAccessor`. Por eso requiere el primer lugar de la cadena. Solo analiza ventanas enteras dentro de la selección y toma hasta 160 repartidas a lo largo del tramo. No exporta audio. El JSFX funciona sin la acción.

La memoria `JPL_HL_v1` transporta una clave temporal en 0, Hz en 1, duración en 2 y las potencias a partir de 3. Se activa la instancia con el parámetro de índice 6 (`slider7`). El JSFX copia los datos locales y pone la clave a cero. No automatizar ese parámetro. El resto de parámetros son reducción, límite, sensibilidad, transición, suavizado, escucha y curva.

## Instalación y verificación

`instalar.cmd` usa `%APPDATA%\REAPER` y no necesita administrador. Para actualizar, copiar nuevamente y recargar el efecto. Para quitarlo, retirar la acción de la lista de acciones y borrar solo los dos archivos indicados en el README.

- REAPER 7.86 x64, conversión por lotes en un perfil temporal con audio sintético a 48 kHz: el original y la salida sin perfil conservaron su nivel. Una referencia de potencia alta inyectada por memoria compartida produjo −12.00 dB en Procesado y una relación de amplitud de 0.74881 en Solo ruido.
- Con el motor compatible ysfx se verificaron compilación, dibujo del panel, captura por clic, borrado, restauración de estado y latencia de 2048 muestras a 44.1, 48 y 96 kHz. En ruido blanco sintético, la atenuación fue de unos 11.9 dB y el tono de 440 Hz mezclado con ruido varió menos de 0.001 dB. `panel.png` procede de esa simulación.
- En Lua 5.4 con la API simulada se probaron selección corta, silencio, canales en contrafase, capturas de 0.25 a 8 s y reutilización de la instancia. La ejecución automatizada de la acción completa con la interfaz de REAPER agotó el tiempo de espera.

## Próxima comprobación manual

Seleccionar una pista con ambiente real y marcar un segundo sin voz. Ejecutar la acción dos veces: debe abrir una sola instancia y mostrar la duración. Guardar y reabrir el proyecto, comprobar que la curva siga presente y comparar la voz en los tres modos. Revisar respiraciones, eses y consonantes suaves. No se ha evaluado la calidad perceptual con voces reales ni la equivalencia con Audition.
