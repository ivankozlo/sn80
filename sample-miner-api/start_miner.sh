#!/bin/bash
# ============================================================================
# Bittensor Subnet 80 - Miner Startup Script
# ============================================================================
# This script starts both vLLM server and the miner API
# 
# Usage:
#   ./start_miner.sh              # Start both services
#   ./start_miner.sh --vllm-only  # Start only vLLM
#   ./start_miner.sh --api-only   # Start only miner API
# ============================================================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
VLLM_PORT=8000
MINER_PORT=8001
MODEL="hugging-quants/Meta-Llama-3.1-8B-Instruct-AWQ-INT4"
MAX_MODEL_LEN=8192
GPU_MEMORY_UTILIZATION=0.9

# Parse arguments
VLLM_ONLY=false
API_ONLY=false

if [ "$1" == "--vllm-only" ]; then
    VLLM_ONLY=true
elif [ "$1" == "--api-only" ]; then
    API_ONLY=true
fi

# Function to check if port is in use
check_port() {
    local port=$1
    if lsof -Pi :$port -sTCP:LISTEN -t >/dev/null 2>&1 ; then
        return 0  # Port is in use
    else
        return 1  # Port is free
    fi
}

# Function to wait for vLLM to be ready
wait_for_vllm() {
    echo -e "${YELLOW}Waiting for vLLM server to be ready...${NC}"
    local max_attempts=60
    local attempt=0
    
    while [ $attempt -lt $max_attempts ]; do
        if curl -s http://localhost:$VLLM_PORT/health > /dev/null 2>&1; then
            echo -e "${GREEN}✅ vLLM server is ready!${NC}"
            return 0
        fi
        attempt=$((attempt + 1))
        sleep 2
    done
    
    echo -e "${RED}❌ vLLM server failed to start within timeout${NC}"
    return 1
}

# Start vLLM server
start_vllm() {
    if check_port $VLLM_PORT; then
        echo -e "${YELLOW}⚠️  Port $VLLM_PORT is already in use. Skipping vLLM startup.${NC}"
        return 0
    fi
    
    echo -e "${BLUE}🚀 Starting vLLM server...${NC}"
    echo -e "${BLUE}📦 Model: $MODEL${NC}"
    echo -e "${BLUE}📍 Server: http://localhost:$VLLM_PORT${NC}"
    echo ""
    
    # Start vLLM in background
    python -m vllm.entrypoints.openai.api_server \
        --model "$MODEL" \
        --host 0.0.0.0 \
        --port $VLLM_PORT \
        --max-model-len $MAX_MODEL_LEN \
        --gpu-memory-utilization $GPU_MEMORY_UTILIZATION \
        --quantization awq \
        > vllm.log 2>&1 &
    
    VLLM_PID=$!
    echo $VLLM_PID > vllm.pid
    echo -e "${GREEN}✅ vLLM server started (PID: $VLLM_PID)${NC}"
    
    # Wait for vLLM to be ready
    wait_for_vllm
}

# Start Miner API
start_miner_api() {
    if check_port $MINER_PORT; then
        echo -e "${YELLOW}⚠️  Port $MINER_PORT is already in use. Skipping miner API startup.${NC}"
        return 0
    fi
    
    # Check if .env exists
    if [ ! -f .env ]; then
        echo -e "${RED}❌ .env file not found!${NC}"
        echo -e "${YELLOW}Please copy .env.example to .env and configure it:${NC}"
        echo -e "${YELLOW}  cp .env.example .env${NC}"
        exit 1
    fi
    
    echo -e "${BLUE}🚀 Starting Miner API...${NC}"
    echo -e "${BLUE}📍 API: http://localhost:$MINER_PORT${NC}"
    echo -e "${BLUE}📚 Docs: http://localhost:$MINER_PORT/docs${NC}"
    echo ""
    
    # Start miner API
    python run.py --production &
    MINER_PID=$!
    echo $MINER_PID > miner.pid
    echo -e "${GREEN}✅ Miner API started (PID: $MINER_PID)${NC}"
}

# Cleanup function
cleanup() {
    echo ""
    echo -e "${YELLOW}🛑 Shutting down services...${NC}"
    
    if [ -f vllm.pid ]; then
        VLLM_PID=$(cat vllm.pid)
        if ps -p $VLLM_PID > /dev/null 2>&1; then
            kill $VLLM_PID 2>/dev/null || true
            echo -e "${GREEN}✅ Stopped vLLM server${NC}"
        fi
        rm -f vllm.pid
    fi
    
    if [ -f miner.pid ]; then
        MINER_PID=$(cat miner.pid)
        if ps -p $MINER_PID > /dev/null 2>&1; then
            kill $MINER_PID 2>/dev/null || true
            echo -e "${GREEN}✅ Stopped Miner API${NC}"
        fi
        rm -f miner.pid
    fi
    
    exit 0
}

# Set up signal handlers
trap cleanup SIGINT SIGTERM

# Main execution
echo "============================================================================"
echo "  Bittensor Subnet 80 - Miner Startup"
echo "============================================================================"
echo ""

if [ "$API_ONLY" = false ]; then
    start_vllm
    sleep 3  # Give vLLM a moment to fully initialize
fi

if [ "$VLLM_ONLY" = false ]; then
    start_miner_api
fi

echo ""
echo "============================================================================"
echo -e "${GREEN}✅ All services started successfully!${NC}"
echo "============================================================================"
echo ""
echo -e "${BLUE}📡 vLLM Server:${NC}    http://localhost:$VLLM_PORT"
echo -e "${BLUE}📡 Miner API:${NC}      http://localhost:$MINER_PORT"
echo -e "${BLUE}📚 API Docs:${NC}       http://localhost:$MINER_PORT/docs"
echo -e "${BLUE}🔧 Health Check:${NC}   http://localhost:$MINER_PORT/health"
echo ""
echo -e "${YELLOW}Press Ctrl+C to stop all services${NC}"
echo ""

# Wait for user interrupt
wait

