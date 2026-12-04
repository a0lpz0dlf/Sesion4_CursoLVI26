# Una plataforma de datos en una hoja de cálculo de Google, sin programar

Con una hoja de cálculo de Google se pueden reproducir las cuatro capas de una plataforma de datos. No sustituye a una plataforma de verdad, pero sirve para entender qué hace cada capa y resuelve muchas necesidades de una finca pequeña o de un trabajo de fin de máster.

| Capa | En la plataforma FIWARE | En la hoja de cálculo |
|---|---|---|
| 1 · Ingesta | Un proceso de Node-RED pide el dato a Open-Meteo | La función `IMPORTDATA` pide el dato a Open-Meteo |
| 2 · Almacén | Orion-LD y TimescaleDB | La hoja `datos` |
| 3 · Procesado | Otro proceso calcula la ET0 y la guarda | Las fórmulas de la hoja `calculo` |
| 4 · Servicio | Panel de Grafana | La hoja `panel`: cifras, gráficas y un aviso |

Necesitas una cuenta de Google y el fichero `Plantilla – Plataforma de datos en hoja de cálculo.xlsx`.

## Puesta en marcha (10 minutos)

**1. Sube la plantilla.** Entra en <https://drive.google.com>, pulsa «Nuevo → Subir archivo» y elige la plantilla. Ábrela con doble clic y, en el menú, «Archivo → Guardar como Hoja de cálculo de Google». Trabaja a partir de ahora en la copia nueva.

**2. Cambia la configuración regional.** «Archivo → Configuración → Configuración regional: Estados Unidos → Guardar ajustes». Open-Meteo envía los decimales con punto (`18.4`); con la configuración de España, Google los interpretaría como fechas. Con este cambio, dentro de esta hoja los decimales se escriben con punto y las fórmulas separan sus argumentos con comas.

**3. Indica tu finca.** En la hoja `ajustes`, escribe la latitud y la longitud en las celdas amarillas (en Google Maps, clic derecho sobre el mapa; decimales con punto). La celda B6 construye sola la dirección de la consulta.

**4. Conecta la ingesta.** Ve a la hoja `datos`. Trae datos de ejemplo inventados. Selecciónalo todo (Ctrl + A, o Cmd + A en Mac), bórralo (Supr) y escribe en la celda A1:

```
=IMPORTDATA(ajustes!B6)
```

Si aparece un aviso pidiendo permiso para acceder a datos externos, acéptalo. En unos segundos la hoja se llena con los últimos 30 días reales: dos filas con datos de la ubicación, una fila en blanco, la fila de cabecera (`time`, `temperature_2m_max (°C)`...) y, debajo, una fila por día.

**5. Mira el resultado.** La hoja `calculo` toma esos datos y obtiene la ET0 de cada día en cinco pasos, uno por columna; pasa el ratón por cada cabecera para leer qué hace. La hoja `panel` resume el periodo, dibuja tres gráficas y muestra un aviso cuando la lluvia menos la ET0 baja del umbral fijado en `ajustes`.

Mientras el documento está abierto, Google repite la consulta cada hora. Para forzarla antes, borra la celda A1 de `datos` y vuelve a escribir la fórmula.

## Qué hace cada columna de `calculo`

| Columna | Qué contiene | De dónde sale |
|---|---|---|
| `dia`, `tmax_c`, `tmin_c`, `lluvia_mm`, `et0_referencia_mm` | Los datos del día | Hoja `datos` |
| `dia_del_anio` | Paso 1 · número de día dentro del año | `=A2-DATE(YEAR(A2),1,0)` |
| `declinacion_rad` | Paso 2 · declinación solar | `=0.409*SIN(2*PI()/365*F2-1.39)` |
| `angulo_ocaso_rad` | Paso 3 · ángulo horario de la puesta de sol | `=ACOS(-TAN(latitud)*TAN(G2))` |
| `ra_mm_dia` | Paso 4 · radiación extraterrestre, en mm/día | FAO-56, ecuación 21, multiplicada por 0,408 |
| `et0_hargreaves_mm` | Paso 5 · la ET0 | `=0.0023*I2*((B2+C2)/2+17.8)*SQRT(B2-C2)` |
| `diferencia_mm` | Nuestro cálculo menos la referencia | `=J2-E2` |

La columna `et0_referencia_mm` es la ET0 que publica Open-Meteo, calculada con el método de referencia (FAO-56 Penman-Monteith). Compararla con la nuestra es una validación: indica cuánto se aparta la fórmula sencilla del método completo en tu zona y en esa época del año.

## Para practicar

1. Cambia las coordenadas por las de otra zona (por ejemplo, la costa de Almería: 36.84, −2.46) y observa cómo cambian la ET0 y la diferencia con la referencia.
2. Cambia «Días hacia atrás» a 90. Las fórmulas de `calculo` llegan hasta la fila 100, así que caben. Amplía el rango de las gráficas: clic en la gráfica, tres puntos, «Editar gráfico», «Intervalo de datos».
3. Añade a `panel` una cifra nueva: el número de días con lluvia, con `=COUNTIF(calculo!D2:D100,">0")`.
4. Inserta una gráfica propia: selecciona las columnas `dia` y `diferencia_mm` de `calculo` y pulsa «Insertar → Gráfico».
5. Comparte la hoja con un compañero en modo «lector». Ya tienes un panel compartido.

## Límites

La hoja no acumula histórico: cada consulta sustituye a la anterior y Open-Meteo ofrece como máximo los últimos 92 días. Para conservar un periodo, copia la hoja `datos` y pégala en otra con «Pegado especial → Solo valores». Solo se actualiza mientras el documento está abierto. No admite sensores en directo ni muchas personas escribiendo a la vez con garantías. Y el formato lo decide quien la diseña: otra herramienta no sabrá leerla sin que alguien le explique las columnas. Cuando alguno de estos límites molesta, es el momento de pasar al cuaderno de Colab o a una plataforma.

## Si algo no funciona

| Qué ocurre | Qué hacer |
|---|---|
| `#REF!` en A1 de `datos` | Queda algo escrito en la hoja que impide desplegar los datos. Selecciónalo todo, bórralo y vuelve a escribir la fórmula |
| Las temperaturas aparecen como fechas, o `calculo` queda vacío | Falta el paso 2 (configuración regional). Cámbiala y repite el paso 4 |
| `#N/A` o «No se pudo obtener la URL» | Revisa que la latitud y la longitud estén escritas con punto decimal. Si persiste, Open-Meteo puede estar saturado: espera unos minutos |
| «Cargando...» durante mucho tiempo | Google limita las consultas externas por documento. Espera y no repitas la fórmula en muchas celdas |
| Las gráficas no muestran los días nuevos | Amplía su intervalo de datos (ejercicio 2) |

Datos: [Open-Meteo](https://open-meteo.com/) (CC BY 4.0, uso gratuito no comercial). Fórmulas: Hargreaves y Samani (1985); Allen et al. (1998), FAO-56.
