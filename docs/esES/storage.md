# Memoria, almacenamiento y limpieza

El archivo duradero utiliza cadenas compactas en ElvUI_InspectDataDB para instantáneas de gremio, reportes de profesiones y métricas. El cliente carga SavedVariables en RAM y los escribe en logout o /reload. El servicio mantiene decodificados los datos del grupo actual y el primer plano. Una búsqueda de archivos no relacionada puede descifrar un registro bajo demanda sin tener un segundo archivo permanente decodificado.

Las estadísticas /ec cuentan caracteres guardados, reportes de profesiones, métricas y tamaño de carga llenada. Por ejemplo, una cifra de carga útil de 64 KiB excluye los registros de trabajo decodificados, tablas Lua y objetos UI. No es una medición de memoria completa ni el tamaño exacto del archivo.

Los datos guardados despejados eliminan los engranajes guardados/talents, reportes profesionales y puntuaciones juntas. Las instantáneas de grupo actual siguen disponibles. Una captura posterior puede reconstruir el archivo. Utilice la purga cuando usted tiene la intención de descartar los datos guardados compartidos utilizados por los otros módulos.
