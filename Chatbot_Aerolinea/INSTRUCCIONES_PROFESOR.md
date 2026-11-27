# Céfiro Airlines — instrucciones para abrir el proyecto

## Requisitos

- Windows 10/11.
- Python 3.12 instalado desde [python.org](https://www.python.org/downloads/windows/) con el Python Launcher.
- Conexión a Internet durante la primera preparación y para usar el modelo.
- Una clave de Groq. Puedes usar tu propia clave gratuita desde [console.groq.com/keys](https://console.groq.com/keys).

## Primera apertura

1. Descomprime la carpeta completa del proyecto.
2. Haz doble clic en `arrancar.bat`.
3. La primera vez, el programa prepara las dependencias en la carpeta local de Windows del usuario y construye la base de conocimiento si hace falta. Puede tardar unos minutos y descargar aproximadamente 220 MB.
4. Si se abre el fichero `.env`, pega tu clave después de `GROQ_API_KEY=`, guarda y vuelve a ejecutar `arrancar.bat`.
5. Se abrirá la web en [http://127.0.0.1:8001](http://127.0.0.1:8001). Mantén abierta la ventana de consola mientras la usas.

## Aperturas siguientes

Vuelve a hacer doble clic en `arrancar.bat`. La base RAG y las dependencias se conservan.

## Entrega y seguridad

No incluyas `.env`, claves API, `.venv` ni cachés de Python en la entrega. El fichero `.env.example` sirve de plantilla. Cada persona configura su propia clave.
