@echo off
REM ============================================================================
REM Bittensor Subnet 80 - Miner Startup Script (Windows)
REM ============================================================================
REM This script starts both vLLM server and the miner API on Windows
REM 
REM Usage:
REM   start_miner.bat              REM Start both services
REM   start_miner.bat --vllm-only   REM Start only vLLM
REM   start_miner.bat --api-only    REM Start only miner API
REM ============================================================================

setlocal enabledelayedexpansion

REM Configuration
set VLLM_PORT=8000
set MINER_PORT=8001
set MODEL=hugging-quants/Meta-Llama-3.1-8B-Instruct-AWQ-INT4
set MAX_MODEL_LEN=8192
set GPU_MEMORY_UTILIZATION=0.9

REM Parse arguments
set VLLM_ONLY=false
set API_ONLY=false

if "%1"=="--vllm-only" set VLLM_ONLY=true
if "%1"=="--api-only" set API_ONLY=true

echo ============================================================================
echo   Bittensor Subnet 80 - Miner Startup
echo ============================================================================
echo.

REM Start vLLM server
if "%VLLM_ONLY%"=="false" (
    echo [Starting vLLM Server...]
    echo Model: %MODEL%
    echo Server: http://localhost:%VLLM_PORT%
    echo.
    
    start "vLLM Server" cmd /k "python -m vllm.entrypoints.openai.api_server --model %MODEL% --host 0.0.0.0 --port %VLLM_PORT% --max-model-len %MAX_MODEL_LEN% --gpu-memory-utilization %GPU_MEMORY_UTILIZATION% --quantization awq"
    
    echo Waiting for vLLM to start...
    timeout /t 10 /nobreak >nul
    
    REM Check if vLLM is ready
    set MAX_ATTEMPTS=30
    set ATTEMPT=0
    :wait_vllm
    curl -s http://localhost:%VLLM_PORT%/health >nul 2>&1
    if !errorlevel! equ 0 (
        echo [OK] vLLM server is ready!
        goto vllm_ready
    )
    set /a ATTEMPT+=1
    if !ATTEMPT! lss !MAX_ATTEMPTS! (
        timeout /t 2 /nobreak >nul
        goto wait_vllm
    )
    echo [WARNING] vLLM server may not be ready yet
    :vllm_ready
    echo.
)

REM Start Miner API
if "%API_ONLY%"=="false" (
    REM Check if .env exists
    if not exist .env (
        echo [ERROR] .env file not found!
        echo Please copy .env.example to .env and configure it:
        echo   copy .env.example .env
        pause
        exit /b 1
    )
    
    echo [Starting Miner API...]
    echo API: http://localhost:%MINER_PORT%
    echo Docs: http://localhost:%MINER_PORT%/docs
    echo.
    
    start "Miner API" cmd /k "python run.py --production"
    
    echo.
    echo ============================================================================
    echo   All services started!
    echo ============================================================================
    echo.
    echo vLLM Server:    http://localhost:%VLLM_PORT%
    echo Miner API:      http://localhost:%MINER_PORT%
    echo API Docs:       http://localhost:%MINER_PORT%/docs
    echo Health Check:   http://localhost:%MINER_PORT%/health
    echo.
    echo Services are running in separate windows.
    echo Close those windows to stop the services.
    echo.
)

pause

