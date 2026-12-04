# Sesion4_CursoLVI26
Recursos de las sesiones presenciales del curso de IA en la Agricultura (La Vega Innova). Incluye el material didáctico con los ejemplos explicados en cada sesión y el acceso a los cuadernos para ejecutarlos en Google Colab.

- **Día presencial 1 · Sesión 4:** el material está en la raíz del repositorio y en la carpeta `Taller práctico de la tarde`.
- **Día presencial 2 · Sesión 5:** el material está en la carpeta `Día presencial 2`.

## Día presencial 1 · Sesión 4

### Cuadernos de Google Colab

Para trabajar con uno, ábrelo y guarda una copia en tu Drive (*Archivo > Guardar una copia en Drive*). Así puedes modificarlo sin cambiar el original. Los mismos enlaces están en el PDF `Enlaces trabajo Google colab.pdf`, en la raíz del repositorio.

| Cuaderno | Para qué sirve | Enlace |
| --- | --- | --- |
| Tu ordenador como plataforma de datos | Open-Meteo, base de datos SQLite, ET0, gráficas y aviso de riego | [Abrir en Colab](https://colab.research.google.com/drive/1sL43FzfYOZ_7yy1kzp0RJoNjzcpVUzGR?usp=sharing) |
| Búsqueda de bibliografía científica (OpenAlex) | Literatura científica desde Python. Ejercicio 2 | [Abrir en Colab](https://colab.research.google.com/drive/1AKpKLIot9HkcS1RwQzB5Ofnqz7f2Ia4W?usp=sharing) |
| Datos de estaciones meteorológicas (SiAR) | Datos diarios y horarios del SiAR (requiere alta o CSV) | [Abrir en Colab](https://colab.research.google.com/drive/1I1q8jy3wHniQq_rj1OCds7ve4qo5btSQ) |
| Clima por coordenadas (Open-Meteo) | Lluvia, temperatura y humedad del suelo de cualquier punto. Ejercicio 3 | [Abrir en Colab](https://colab.research.google.com/drive/1kyAsiB3pcS_o385o0FJ_nh5TV_9vKxJ1) |
| Capas para el SIG: estaciones, SIGPAC y ortofoto PNOA (Parte 3) | Recintos de viñedo y ortofoto de una parcela, listos para QGIS o RustGIS. Usa `estaciones_cordoba.csv` | [Abrir en Colab](https://colab.research.google.com/drive/1lNRPEhQzSN4-OWl2Qt6ZJZEWzJqLLrqi) |
| Consulta de parcelas en el Catastro y el SIGPAC | Datos y contorno de parcelas a partir de su referencia, y conversor CSV, GeoJSON y KML. Ejercicio 3 | [Abrir en Colab](https://colab.research.google.com/drive/1sC6xMH70k3xvHdkONoQo1GfTvMBrUQVH) |

### Taller práctico de la tarde

| Fichero | Contenido |
| --- | --- |
| `Taller práctico sesión 4 – Enunciado.pdf` | Enunciado del taller: los cinco ejercicios y el caso de ejemplo |
| `datos_entrenamiento.csv` | Caso de ejemplo: histórico de 3.000 parcelas de olivar (datos simulados) |
| `parcelas_Fuente_Palmera.csv` | Caso de ejemplo: las cinco parcelas que hay que evaluar |
| `estaciones_cordoba.csv` | Estaciones meteorológicas de Córdoba para el cuaderno de capas SIG |

## Día presencial 2 · Sesión 5

Sesión «Asistentes virtuales y gemelos digitales». El material está en la carpeta `Día presencial 2`.

### Asistentes virtuales

| Fichero | Contenido |
| --- | --- |
| `Asistentes virtuales - Teoria (alumnos).html` | Teoría de la sesión: qué es un LLM, tokens, contexto y temperatura, ingeniería de prompts, alucinaciones, herramientas, MCP, RAG, estado del asistente y cómo se prueba |
| `Cuaderno practico - Asistentes virtuales (alumnos).ipynb` | Cuaderno práctico en dos partes: ingeniería de prompts y construcción de un asistente propio |

La teoría es una presentación en HTML. GitHub muestra su código, no la presentación. Descárguela con el botón *Download raw file* y ábrala en el navegador.

El cuaderno se trabaja en dos momentos. La Parte 1 (ingeniería de prompts) va después de las diapositivas 1 a 24 de la teoría. La Parte 2 (herramientas, RAG, estado, evaluación y un asistente propio) va después de las diapositivas 25 a 36 y de la demostración del gemelo digital.

Para que el cuaderno consulte un modelo de IA necesita su propia clave de API. Gemini (Google AI Studio) y Groq la ofrecen gratis. El cuaderno la pide en una casilla oculta y no la guarda en el archivo. Sin clave, funciona en modo `sin_conexion`: muestra cada prompt para copiarlo en su chat habitual y enseña una respuesta de ejemplo.

| Cuaderno | Para qué sirve | Enlace |
| --- | --- | --- |
| Asistentes virtuales | Ingeniería de prompts y construcción de un asistente con herramientas y RAG | [Abrir en Colab](https://colab.research.google.com/github/a0lpz0dlf/Sesion4_CursoLVI26/blob/main/D%C3%ADa%20presencial%202/Cuaderno%20practico%20-%20Asistentes%20virtuales%20%28alumnos%29.ipynb) |

Para trabajar con él, ábralo y guarde una copia en su Drive (*Archivo > Guardar una copia en Drive*).

### Gemelos digitales

| Fichero | Contenido |
| --- | --- |
| `Presentacion_GemelosDigitales_Sesion5LVI26.pdf` | Teoría de la sesión: qué es un gemelo digital, cómo se representa y se visualiza, cómo se construye, y los casos de uso del bosque mediterráneo y del olivar |
| `Practica_SuOlivarGemelo.ipynb` | Cuaderno de la práctica «Su olivar gemelo» |

En la práctica se construye, paso a paso, el gemelo digital de una finca de olivar. Termina en una aplicación web propia con el relieve en 3D, sensores simulados, modelos de alerta (riesgo de helada y repilo) y simulación de escenarios.

| Cuaderno | Para qué sirve | Enlace |
| --- | --- | --- |
| Su olivar gemelo | De la finca SIGPAC al gemelo digital, con su aplicación web en Gradio | [Abrir en Colab](https://colab.research.google.com/drive/1eKBZbwJMXMEt8XW1iKxcwTLgpYmGsavn?usp=sharing) |

Para trabajar con él, ábralo y guarde una copia en su Drive (*Archivo > Guardar una copia en Drive*). También puede subir a Colab el fichero `Practica_SuOlivarGemelo.ipynb` de la carpeta.
