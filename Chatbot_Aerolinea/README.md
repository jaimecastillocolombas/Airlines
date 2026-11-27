# Céfiro Airlines · Brisa

**Brisa** es una asistente virtual para la web de una aerolínea ficticia, Céfiro Airlines. El sitio combina una portada de aerolínea con un chat flotante que puede ampliarse a pantalla completa.

> Proyecto académico de Deep Learning, ICADE · Universidad Pontificia Comillas. Céfiro Airlines y todas sus normas, rutas, tarifas y cifras son ficticias. Este repositorio contiene la aplicación web y sus datos de demostración; el plan de negocio y el speech se preparan aparte.

## Qué incluye

- Portada responsive de Céfiro Airlines con destinos y servicios.
- Brisa accesible desde una burbuja en la esquina, en modo pequeño o a pantalla completa.
- Respuestas basadas en las normas de la aerolínea, con fragmentos recuperados mediante RAG.
- Agentes especializados coordinados por un supervisor: documentalista y calculadora.
- Cálculos de equipaje, compensaciones por retraso, cancelaciones, cambios y millas.
- Visualización del recorrido del agente, fuentes citadas y modo claro/oscuro.

## Tecnologías y arquitectura

- **Interfaz:** HTML, CSS y JavaScript.
- **API:** FastAPI; transmite el progreso de cada respuesta a la web.
- **Agentes:** LangChain y LangGraph.
- **Búsqueda documental:** ChromaDB y embeddings locales con FastEmbed.
- **Herramientas de búsqueda:** servidor MCP creado con FastMCP.
- **Modelo de lenguaje:** Groq por defecto, configurable en `.env`. El proveedor puede aplicar límites de uso.

```mermaid
flowchart TD
    U[Pasajero en la web] -->|POST /api/chat| API[FastAPI · server.py]
    API --> G[LangGraph · supervisor]
    G --> D[Documentalista]
    G --> C[Calculadora]
    D -->|MCP| M[FastMCP · buscar_normas]
    M --> DB[(ChromaDB)]
    DOCS[docs · normas ficticias] --> ING[Ingesta y embeddings]
    ING --> DB
    D --> G
    C --> G
    G --> R[Respuesta con fuentes]
    R --> API
```

La calculadora recibe del documentalista las reglas y cifras que necesita. Así, los criterios de la aerolínea se mantienen en los documentos y no duplicados dentro de las herramientas de cálculo.

## Requisitos

- Windows 10/11 para el lanzador `arrancar.bat`.
- Python 3.12 recomendado (3.10 o posterior).
- Conexión a Internet para instalar las dependencias, descargar el modelo local de embeddings y consultar el modelo de lenguaje.
- Una clave de Groq propia: [crear clave en Groq](https://console.groq.com/keys).

## Inicio rápido en Windows

1. Descarga o clona este repositorio.
2. Instala Python 3.12 desde [python.org](https://www.python.org/downloads/windows/) y activa el Python Launcher durante la instalación.
3. En la carpeta del proyecto, ejecuta `arrancar.bat`.
4. En el primer inicio, el lanzador crea un entorno Python separado en `%LOCALAPPDATA%\CefiroAirlines\venv`, instala las dependencias y prepara ChromaDB si todavía no existe.
5. Si no existe `.env`, se crea a partir de `.env.example` y se abre para editar. Añade tu clave en `GROQ_API_KEY=`, guarda el archivo y vuelve a ejecutar `arrancar.bat`.
6. Abre [http://127.0.0.1:8001](http://127.0.0.1:8001). Mantén abierta la ventana de terminal mientras uses la aplicación.

La primera preparación puede tardar unos minutos. Si no existe la base vectorial, la ingesta descarga además el modelo multilingüe de embeddings (aproximadamente 220 MB). Para instrucciones breves, consulta [INSTRUCCIONES_PROFESOR.md](INSTRUCCIONES_PROFESOR.md).

## Inicio manual

Desde una terminal en la raíz del proyecto, con Python disponible:

```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
```

Edita `.env` y configura `GROQ_API_KEY`. Después, prepara los documentos y arranca el servidor:

```powershell
python -m app.ingesta
python server.py
```

Visita `http://127.0.0.1:8001`. En Windows, ejecuta `python server.py` directamente; no uses `uvicorn --reload`, porque el servidor MCP necesita iniciar un proceso aparte.

## Configuración

`.env.example` contiene la plantilla de configuración. Como mínimo, configura:

```dotenv
GROQ_API_KEY=tu_clave_de_groq
MODELO=groq:openai/gpt-oss-120b
PUERTO=8001
```

El modelo se puede cambiar mediante `MODELO`. También existe una opción alternativa para Ollama, configurada con las variables `PROVEEDOR`, `OLLAMA_URL` y `MODELO_OLLAMA`; consulta `app/config.py` y `.env.example`.

## Estructura del repositorio

```text
.
├── app/                     # grafo, agentes, herramientas, MCP e ingesta
├── assets/                  # recursos visuales
├── docs/                    # normas ficticias usadas por el RAG
├── web/                     # portada, chat y estilos
├── arrancar.bat             # preparación y arranque para Windows
├── INSTRUCCIONES_PROFESOR.md
├── main.py                  # ejecución del grafo desde consola
├── probar_mcp.py            # utilidad para el servidor MCP
├── requirements.txt
├── server.py                # API FastAPI y servidor web
└── .env.example             # plantilla sin credenciales
```

`chroma_db/` se genera localmente a partir de los documentos de `docs/`; no hace falta versionarla.

## Seguridad antes de subir a GitHub

- **No subas `.env` ni claves API.** El archivo `.gitignore` excluye `.env`, `.venv/`, `chroma_db/` y cachés.
- `.env.example` sí se puede subir: solo contiene valores de ejemplo.
- Si utilizas la web de GitHub para cargar archivos, comprueba que `.env` no esté seleccionado; la web no aplica automáticamente tu `.gitignore` a una selección manual.
- Si una clave real llega a subirse a un repositorio, aunque luego se borre, revócala y crea otra.

Para subir desde una terminal a un repositorio ya conectado como `origin`:

```bash
git status --short
git add .
git commit -m "Documenta el proyecto Céfiro Airlines"
git push origin main
```

Si creas un repositorio remoto nuevo, añade su URL con `git remote add origin URL_DEL_REPOSITORIO` antes del `git push`.

## Ejemplos de preguntas

- «Mi vuelo Madrid–Nueva York llegó con cinco horas de retraso por una avería. ¿Qué compensación contempla la normativa de Céfiro?»
- «¿Cuánto cuestan dos maletas facturadas en un billete Basic de ida y vuelta a Roma?»
- «Compré un billete Flex y quiero cancelarlo. ¿Qué importe se devuelve según las condiciones?»
- «¿Cuántas millas se ganan en un vuelo de ida y vuelta Madrid–Atenas?»

