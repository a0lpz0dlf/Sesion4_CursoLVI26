# Node-RED con el nodo de PostgreSQL y los procesos de la clase ya cargados
ARG NODERED_VERSION=4.1.17-22
FROM nodered/node-red:${NODERED_VERSION}

# Nodo para leer tablas de la base de datos desde un proceso
RUN npm install --no-audit --no-fund --no-update-notifier node-red-contrib-postgresql@0.16.2

# Procesos de la clase. Se copian a /data solo la primera vez, para no pisar los
# cambios que hagas después en el editor. La imagen original de Node-RED ya trae
# un flows.json vacío en /data, así que la primera vez se reconoce por una marca
# propia (.procesos-cargados) y no por la existencia de flows.json.
COPY flows.json settings.js /usr/src/node-red/procesos-iniciales/

ENTRYPOINT ["sh", "-c", "if [ ! -f /data/.procesos-cargados ]; then cp /usr/src/node-red/procesos-iniciales/flows.json /usr/src/node-red/procesos-iniciales/settings.js /data/ && touch /data/.procesos-cargados && echo 'Procesos de la plataforma cargados en Node-RED'; fi; if [ -x ./entrypoint.sh ]; then exec ./entrypoint.sh; else exec npm --no-update-notifier --no-fund start --cache /data/.npm -- --userDir /data; fi"]
