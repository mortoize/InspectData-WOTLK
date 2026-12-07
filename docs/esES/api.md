# Addon API y callbacks

Los consumidores usan ElvUI[1].InspectData. GetCharacter devuelve una instantánea compartida y su estado. Use Solicitar una unidad direccional, y WatchUnit para el jugador visible mientras que la herramienta necesita. Libera el reloj cuando se cierra la vista. Lea GetGroup para el partido actual o la redada.

Treat devolvió instantáneas y tablas de grupo como sólo lectura. Registre un callback una vez, maneje las notificaciones pertinentes UPDATE, ROSTER, PROFESSIONS y PURGED, y descríbete cuando termine. Después de PURGED, cachés de visualización derivada gota sin reescribir inmediatamente el archivo aclarado.

Un proveedor métrico utiliza Fingerprint y SetMetric, y un profesional usa SetProfessions con su fuente. Se rechaza un métrico escrito para una instantánea reemplazada. API.txt en la carpeta addon lista firmas, vidas y limitaciones de entrada.
