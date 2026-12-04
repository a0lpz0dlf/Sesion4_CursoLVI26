# Plataforma de datos agrícola con FIWARE · guía para ponerla en marcha

Esta carpeta contiene una plataforma de datos completa y ya configurada. Al arrancarla, sin tocar nada, hace cuatro cosas por sí sola:

1. Descarga la meteorología horaria de una finca desde Open-Meteo (los últimos 7 días al empezar y, después, cada hora nueva).
2. Guarda cada dato en una base de datos, con su fecha y su unidad.
3. Calcula la evapotranspiración de referencia (ET0) de cada día a partir de esos datos y guarda también el resultado.
4. Lo enseña todo en un panel que se actualiza solo.

Además incluye una sonda de suelo simulada que emite una lectura cada 10 segundos, para que veas el panel moverse en directo.

No hace falta saber programar para seguir esta guía. Sí hace falta instalar un programa (Docker Desktop) y escribir tres órdenes en una ventana de terminal.

Si no has usado nunca Docker, en la carpeta `anexos-docker` (junto a esta) hay dos documentos de apoyo: el **Anexo A** explica qué es y el **Anexo B** guía la instalación y el uso en Windows, paso a paso.

---

## 1. Qué necesitas

| | |
|---|---|
| Ordenador | Windows 10/11, macOS o Linux, con 8 GB de memoria RAM o más |
| Espacio en disco | Unos 6 GB libres |
| Conexión a Internet | Para la primera descarga (unos 3 GB) y para que lleguen los datos de Open-Meteo |
| Programa | Docker Desktop (gratuito para uso personal y docente) |

### Instalar Docker Desktop

Docker es el programa que permite arrancar todas las piezas de la plataforma con una sola orden, sin instalarlas una a una. Se descarga de <https://www.docker.com/products/docker-desktop/>.

**Windows.** Ejecuta el instalador y deja marcada la opción «Use WSL 2». Al terminar te pedirá reiniciar. Si al abrir Docker Desktop aparece un aviso sobre WSL, abre «Windows PowerShell» como administrador, escribe `wsl --update`, pulsa Intro y reinicia el ordenador.

**Mac.** Elige el instalador que corresponde a tu procesador (Apple o Intel; lo ves en el menú de la manzana, «Acerca de este Mac»). Si tu Mac tiene procesador Apple (M1, M2, M3...), abre después Docker Desktop, entra en *Settings → General* y marca «Use Rosetta for x86_64/amd64 emulation on Apple Silicon».

**En los dos casos**, abre Docker Desktop y espera a que el icono de la ballena deje de moverse. Docker tiene que estar abierto siempre que quieras usar la plataforma.

---

## 2. Arrancar la plataforma

1. Copia la carpeta `plataforma-fiware` a tu ordenador, por ejemplo al Escritorio.
2. Abre una terminal **dentro de esa carpeta**:
   - Windows: abre la carpeta en el Explorador, haz clic derecho en un hueco vacío y elige «Abrir en Terminal».
   - Mac: abre la aplicación «Terminal», escribe `cd ` (con un espacio detrás), arrastra la carpeta a la ventana y pulsa Intro.
3. Escribe esta orden y pulsa Intro:

```
docker compose up -d
```

La primera vez tarda entre 5 y 15 minutos, según tu conexión, porque descarga todas las piezas. Las siguientes veces arranca en menos de un minuto. Cuando termina verás una lista de líneas acabadas en `Started` o `Healthy`.

4. Espera un minuto más y abre en el navegador <http://localhost:3000>. Debería aparecer el panel de la finca con datos.

Para comprobar que todo está en marcha:

```
docker compose ps
```

Todas las líneas deben decir `Up` (y `healthy` las que lo indican). La línea `agro-vistas` no aparece o aparece como `Exited (0)`: es correcto, es un ayudante que prepara las tablas y termina.

---

## 3. Qué hay dentro y dónde se ve

| Para ver... | Abre en el navegador | Entrada |
|---|---|---|
| El **panel** con las gráficas | <http://localhost:3000> | No pide nada. Para modificarlo: botón «Sign in», usuario `admin`, contraseña `admin` |
| Los **procesos** automáticos | <http://localhost:1880> | No pide nada |
| Las **tablas** de la base de datos | <http://localhost:8081> | No pide nada: entra directamente. Si apareciera la pantalla de identificación: motor `PostgreSQL`, servidor `timescale-db`, usuario `orion`, contraseña `orion`, base de datos `orion` |

Cada pieza corresponde a una de las cuatro capas de una plataforma de datos:

| Capa | Pieza | Qué hace aquí |
|---|---|---|
| 1 · Ingesta | Node-RED, proceso 1 | Pide el dato a Open-Meteo y lo traduce al formato común |
| 2 · Almacén | Orion-LD + MongoDB + TimescaleDB | Recibe los datos por una puerta única y guarda el último valor y el histórico |
| 3 · Procesado | Node-RED, proceso 2 | Lee la meteorología de cada día, calcula la ET0 y devuelve el resultado al almacén |
| 4 · Servicio | Grafana y Adminer | El panel y la consulta de las tablas |

Orion-LD, la pieza central, es el componente principal de FIWARE: todo dato entra y sale por él, siempre con el mismo formato (NGSI-LD). Por eso el panel no necesita saber si un dato viene de Open-Meteo, de una sonda o de un cálculo.

---

## 4. Recorrido guiado (20 minutos)

### 4.1 El panel

Abre <http://localhost:3000>. Arriba hay cinco cifras con el último valor de cada variable. Debajo, la temperatura y la humedad relativa de los últimos 7 días y la sonda de suelo en directo (observa cómo avanza la línea cada pocos segundos y cómo sube de golpe cuando «se riega»), la lluvia por hora, la ET0 de cada día y las temperaturas máxima y mínima. Al final hay dos tablas: son las mismas que verás en la base de datos.

Prueba a cambiar el periodo con el selector de arriba a la derecha («Last 7 days») y a pasar el ratón por una gráfica para leer los valores.

### 4.2 Los procesos

Abre <http://localhost:1880>. Cada pestaña es un proceso, dibujado como una cadena de cajas por las que pasa el dato de izquierda a derecha.

![Proceso 1: captura](guia/img/nodered-1.png)

**1 · Captura (Open-Meteo).** Un temporizador lo lanza al arrancar y cada 15 minutos. Prepara la petición, la envía a Open-Meteo, traduce la respuesta al formato común y guarda en la plataforma solo las horas que todavía no tenía. Bajo las cajas se lee cuántas horas ha guardado.

![Proceso 2: cálculo](guia/img/nodered-2.png)

**2 · Cálculo (ET0).** Cada 5 minutos pregunta a la base de datos qué días tienen las 24 horas de meteorología y aún no tienen ET0. Para cada uno aplica la fórmula de Hargreaves-Samani y guarda el resultado. Si haces doble clic en la caja «Calcular ET0 (Hargreaves)» verás la fórmula escrita; ciérrala con «Cancelar».

**3 · Sonda simulada.** Inventa una lectura de humedad y temperatura de suelo cada 10 segundos.

**4 · Consultas.** Botones para preguntar a la plataforma. Pulsa el cuadradito gris a la izquierda de «ET0 de cada día» y mira la respuesta en la pestaña del insecto (depuración), a la derecha.

![Consultas](guia/img/nodered-4.png)

### 4.3 Las tablas

Abre <http://localhost:8081>. Se entra directamente en la base de datos de la plataforma. Si apareciera la pantalla de identificación de la imagen, rellénala como indica la tabla del apartado 3 y pulsa «Login».

![Pantalla de identificación, por si apareciera](guia/img/adminer-1-entrada.png)

En la columna de la izquierda aparecen las tablas. Pulsa sobre el nombre de una para ver su contenido:

| Tabla | Contenido | Una fila es... |
|---|---|---|
| `meteo` | Temperatura, humedad, lluvia y viento | una hora |
| `meteo_diaria` | Máxima, mínima, media y lluvia | un día |
| `et0_diaria` | Resultado del cálculo de ET0 | un día |
| `sonda_suelo` | Lecturas de la sonda simulada | una lectura (cada 10 s) |
| `datos` | Todo junto, en formato largo | un valor de una variable |
| `attributes` | La tabla original donde Orion-LD lo guarda todo | un valor de una variable |

![Tabla meteo](guia/img/adminer-3-meteo.png)

Las cinco primeras son **vistas**: maneras ordenadas de mirar la tabla `attributes`, que es donde está realmente el dato. Compara `meteo` con `attributes` para ver la diferencia entre un dato guardado de forma genérica y un dato presentado para leerlo.

Para descargar una tabla a tu ordenador, ábrela y pulsa «Exportar» al pie; elige formato CSV. El fichero se abre con Excel o LibreOffice.

También puedes escribir tus propias consultas en «Comando SQL». Por ejemplo, la lluvia y la ET0 de cada día, juntas:

```sql
SELECT m.dia, m.lluvia_mm, e.et0_mm_dia
FROM meteo_diaria m
LEFT JOIN et0_diaria e ON e.dia = m.dia
ORDER BY m.dia;
```

---

## 5. Experimentos

**Cambia la finca.** Abre el fichero `.env` con el Bloc de notas (en Mac, con TextEdit; el fichero puede estar oculto: en Finder se muestra con Cmd + Mayús + punto). Cambia `LATITUD` y `LONGITUD` por las de tu parcela, con punto decimal. Las coordenadas de cualquier lugar se obtienen en Google Maps con clic derecho sobre el mapa. Después, para empezar de cero con la nueva ubicación:

```
docker compose down -v
docker compose up -d
```

**Comprueba una ET0 a mano.** Abre la tabla `et0_diaria`, toma un día y aplica la fórmula con una calculadora:

ET0 = 0,0023 × Ra × (Tmedia + 17,8) × √(Tmax − Tmin), con Tmedia = (Tmax + Tmin) / 2

Los valores de Ra, Tmax y Tmin están en la misma fila. Debe salirte el mismo número que en la columna `et0_mm_dia`.

**Añade una gráfica al panel.** Entra en el panel como `admin`, pulsa «Edit» y luego «Add → Visualization». Cambia el editor a modo «Code» y pega:

```sql
SELECT fecha_hora_utc AS "time", viento_kmh AS "Viento (km/h)"
FROM meteo
WHERE $__timeFilter(fecha_hora_utc)
ORDER BY 1
```

Pulsa «Apply» y guarda con el icono del disquete.

**Cambia el riego de la sonda.** En los procesos, pestaña 3, haz doble clic en «Inventar lectura», cambia `0.18` por `0.25` (la sonda se regará antes), pulsa «Hecho» y después el botón rojo de arriba a la derecha («Instanciar» o «Deploy»). El cambio se ve en el panel en un par de minutos.

---

## 6. Parar, volver a arrancar y borrar

```
docker compose down        # parar: los datos se conservan
docker compose up -d       # volver a arrancar
docker compose down -v     # parar y borrar todos los datos (empezar de cero)
```

Mientras la plataforma está parada no se descargan datos, pero al volver a arrancarla el proceso 1 recupera los últimos 7 días.

---

## 7. Si algo no funciona

| Qué ocurre | Causa probable | Qué hacer |
|---|---|---|
| `docker: command not found` o «no se reconoce como un comando» | Docker Desktop no está instalado o no está abierto | Ábrelo y espera a que la ballena deje de moverse |
| `Cannot connect to the Docker daemon` | Docker Desktop está cerrado | Ídem |
| `no configuration file provided` | La terminal no está dentro de la carpeta `plataforma-fiware` | Repite el paso 2 del apartado 2 |
| `port is already allocated` | Otro programa usa ese puerto | Abre `.env`, cambia el puerto que indica el mensaje (por ejemplo `PUERTO_PANEL=3001`) y repite `docker compose up -d`. La dirección pasa a ser `localhost:3001` |
| El panel se abre pero las gráficas dicen «No data» | Acaba de arrancar | Espera dos minutos y recarga la página |
| La meteorología sale, la ET0 no | El cálculo se lanza unos 40 segundos después de arrancar y solo para días completos | Espera cinco minutos. El día de hoy no tendrá ET0 hasta mañana |
| Los procesos (<http://localhost:1880>) aparecen vacíos | La pieza de los procesos se construyó con una versión anterior de esta carpeta | `docker compose up -d --build`. Los procesos se cargan solos al arrancar |
| Quiero conectar otro programa (QGIS, DBeaver, Excel...) a la base de datos | El puerto de la base de datos no está abierto hacia tu ordenador | En `docker-compose.yml`, quita el `#` de las dos líneas del puerto `5432` de `timescale-db` y repite `docker compose up -d`. Servidor `localhost`, puerto `5432`, usuario `orion`, contraseña `orion`, base de datos `orion` |
| No llega meteorología | Sin conexión a Internet, o Open-Meteo no responde | Abre los procesos (pestaña 1), activa la caja verde «Ver respuesta de Open-Meteo» y pulsa el cuadradito del temporizador para ver el error |
| En un Mac con procesador Apple va muy lento | Falta activar Rosetta | Apartado 1, «Mac» |
| Quiero ver los mensajes internos de una pieza | | `docker compose logs orion` (o `nodered`, `grafana`, `vistas`...) |

---

## 8. Qué hay en la carpeta

```
plataforma-fiware/
├── LEEME.md                 esta guía
├── docker-compose.yml       la lista de piezas y cómo se conectan
├── .env                     ajustes: ubicación de la finca y puertos
├── nodered/                 los procesos (flows.json) y su configuración
├── sql/vistas.sql           las tablas legibles (meteo, meteo_diaria, et0_diaria...)
├── grafana/                 el panel y su conexión con la base de datos
├── modelos-de-datos/        el vocabulario común: qué significa cada nombre
└── config/                  ajustes internos
```

## 9. Límites de esta versión

Es una plataforma para aprender, no para dejarla funcionando en una explotación. No tiene contraseñas serias ni cifrado, guarda los datos en tu propio ordenador y no hace copias de seguridad. Los datos de Open-Meteo proceden de modelos meteorológicos, no de una estación instalada en la finca, y su uso gratuito es solo para fines no comerciales. La ET0 se calcula con la fórmula de Hargreaves-Samani, que solo necesita temperaturas; el método de referencia, FAO-56 Penman-Monteith, necesita además radiación, humedad y viento. El día se cuenta en hora UTC, una o dos horas por detrás de la hora peninsular.

Datos meteorológicos: [Open-Meteo](https://open-meteo.com/) (licencia CC BY 4.0).
