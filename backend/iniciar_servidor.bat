@echo off
echo ============================================
echo  Iniciando Backend FastAPI
echo ============================================
echo.
echo IP del servidor: 192.168.1.80
echo Puerto: 8000
echo.
echo Para detener el servidor, presiona Ctrl+C
echo ============================================
echo.

REM Activar entorno virtual
call venv\Scripts\activate.bat

REM Iniciar uvicorn escuchando en todas las interfaces de red
echo Iniciando uvicorn...
uvicorn main:app --host 0.0.0.0 --port 8000 --reload

pause
