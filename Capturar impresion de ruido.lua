-- Acción de REAPER: analiza la selección de tiempo antes de los efectos de pista.
local r = reaper
local n, salto = 2048, 512
local ruta = "JPL/HuellaLimpia.jsfx"
local titulo = "Capturar impresión de ruido"

--- Muestra los errores de captura sin modificar la grabación.
local function avisar(texto)
    r.ShowMessageBox(texto, titulo, 0)
end

--- Consulta la frecuencia efectiva de la línea de tiempo en muestras por segundo.
local function frecuencia()
    local muestras = tonumber(r.format_timestr_pos(1, "", 4))
    local inicio = tonumber(r.format_timestr_pos(0, "", 4))
    if muestras and inicio and muestras > inicio then
        return muestras - inicio
    end

    local _, valor = r.GetAudioDeviceInfo("SRATE")
    return tonumber(valor)
end

--- Estima potencia por banda con la misma ventana y el mismo enlace estéreo que el JSFX.
local function analizar(acceso, inicio, duracion, hz)
    local audio = r.new_array(2 * n)
    local izq, der = r.new_array(n), r.new_array(n)
    local ventana, perfil = {}, {}
    for i = 1, n do
        ventana[i] = 0.5 - 0.5 * math.cos(2 * math.pi * (i - 1) / n)
    end
    for k = 0, n / 2 do perfil[k] = 0 end

    -- 1. Acotar el trabajo incluso en selecciones largas y cubrir ambos extremos.
    local margen = math.floor(duracion * hz) - n
    local cantidad = math.min(160, 1 + math.floor(margen / salto))
    local validas = 0
    for paso = 0, cantidad - 1 do
        local t = inicio + math.floor(paso * margen / math.max(1, cantidad - 1)) / hz
        audio.clear()
        local resultado = r.GetAudioAccessorSamples(acceso, hz, 2, t, n, audio)
        if resultado < 0 then return nil end
        if resultado == 1 then
            local energia = 0
            for i = 1, n do
                izq[i] = audio[2 * i - 1] * ventana[i]
                der[i] = audio[2 * i] * ventana[i]
                energia = energia + izq[i]^2 + der[i]^2
            end

            -- 2. Ignorar huecos digitales. DC y Nyquist ocupan el primer par.
            if energia > 1e-12 then
                izq.fft_real(n, true)
                der.fft_real(n, true)
                perfil[0] = perfil[0] + (izq[1]^2 + der[1]^2) / 2
                perfil[n / 2] = perfil[n / 2] + (izq[2]^2 + der[2]^2) / 2
                for k = 1, n / 2 - 1 do
                    local j = 2 * k + 1
                    perfil[k] = perfil[k] + (izq[j]^2 + izq[j+1]^2 + der[j]^2 + der[j+1]^2) / 2
                end
                validas = validas + 1
            end
        end
    end

    if validas == 0 or n + (validas - 1) * salto < 0.2 * hz then return nil end
    for k = 0, n / 2 do perfil[k] = perfil[k] / validas end
    return perfil
end

--- Reconoce el identificador del efecto en rutas de Windows y de otros sistemas.
local function coincide(id)
    return id and id:gsub("\\", "/"):sub(-#ruta) == ruta
end

--- Localiza el JSFX por archivo aunque el usuario haya cambiado el nombre de la instancia.
local function buscar(pista)
    for i = 0, r.TrackFX_GetCount(pista) - 1 do
        local _, id = r.TrackFX_GetNamedConfigParm(pista, i, "fx_ident")
        if coincide(id) then return i end
    end
end

--- Usa el nombre del navegador de FX si la versión de REAPER no resuelve la ruta directa.
local function insertar(pista)
    local fx = r.TrackFX_AddByName(pista, "JS: " .. ruta, false, -1000)
    if fx >= 0 or not r.EnumInstalledFX then return fx end

    local i = 0
    while true do
        local existe, nombre, id = r.EnumInstalledFX(i)
        if not existe then return -1 end
        if coincide(id) then return r.TrackFX_AddByName(pista, nombre, false, -1000) end
        i = i + 1
    end
end

--- Envía solo el espectro al efecto elegido; el identificador distingue capturas sucesivas.
local function enviar(pista, fx, perfil, duracion, hz)
    local anterior = r.gmem_attach("JPL_HL_v1")
    local clave = math.random(1, 16000000)
    r.gmem_write(0, 0)
    r.gmem_write(1, hz)
    r.gmem_write(2, duracion)
    for k = 0, n / 2 do r.gmem_write(3 + k, perfil[k]) end
    r.gmem_write(0, clave)
    local ok = r.TrackFX_SetParam(pista, fx, 6, clave)
    r.TrackFX_EndParamEdit(pista, fx, 6)
    r.gmem_attach(anterior or "")
    return ok
end

--- Valida la selección y agrega el efecto al principio de la cadena solo si falta.
local function capturar()
    -- 1. La fuente del accesor es previa a los FX, por lo que el orden debe coincidir.
    if r.CountSelectedTracks(0) ~= 1 then return avisar("Selecciona una sola pista de audio.") end
    local pista = r.GetSelectedTrack(0, 0)
    local inicio, fin = r.GetSet_LoopTimeRange(false, false, 0, 0, false)
    local duracion = fin - inicio
    if duracion < 0.25 then
        return avisar("Marca en la regla al menos 0.25 s de ruido de fondo sin voz.")
    end
    local hz = frecuencia()
    if not hz or hz < 8000 then return avisar("Revisa la frecuencia de muestreo del proyecto.") end
    local fx = buscar(pista)
    if fx and fx ~= 0 then
        return avisar("Mueve el reductor al primer lugar de la cadena o captura durante la reproducción.")
    end
    if fx and (r.TrackFX_GetOffline(pista, fx) or not r.TrackFX_GetEnabled(pista, fx)) then
        return avisar("Activa el reductor en la pista antes de capturar.")
    end

    -- 2. Liberar el accesor incluso si falla la lectura del medio.
    local acceso = r.CreateTrackAudioAccessor(pista)
    if not acceso then return avisar("No se pudo leer la pista seleccionada.") end
    local ok, perfil = pcall(analizar, acceso, inicio, duracion, hz)
    r.DestroyAudioAccessor(acceso)
    if not ok then return avisar("No se pudo analizar la selección: " .. tostring(perfil)) end
    if not perfil then return avisar("No hay suficiente audio. Selecciona un tramo con ruido audible.") end

    -- 3. Agrupar la inserción y la captura en una sola operación de deshacer.
    r.Undo_BeginBlock()
    fx = fx or insertar(pista)
    if fx < 0 then
        avisar("No se encontró el efecto. Instala " .. ruta .. " en Effects y actualiza la lista de FX.")
    elseif enviar(pista, fx, perfil, duracion, hz) then
        r.TrackFX_Show(pista, fx, 3)
    else
        avisar("No se pudo enviar la impresión al efecto. Vuelve a capturar.")
    end
    r.Undo_EndBlock(titulo, 2)
end

capturar()
