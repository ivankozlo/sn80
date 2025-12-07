# Bittensor Subnet 80 - Mining Setup Guide

Complete guide to set up your miner with self-hosted LLMs (vLLM + AWQ model).

## 📋 Prerequisites

### Hardware Requirements
- **GPU**: NVIDIA GPU with CUDA support (4GB+ VRAM recommended)
- **RAM**: 8GB+ system RAM
- **Storage**: 20GB+ free space for model files
- **OS**: Linux (recommended) or Windows with WSL2

### Software Requirements
- Python 3.10 or higher
- CUDA 11.8+ or 12.1+ (for GPU support)
- Bittensor wallet (coldkey and hotkey)
- Registered on Bittensor Subnet 80

## 🚀 Quick Start

### Step 1: Install Dependencies

```bash
cd sample-miner-api

# Install Python dependencies
pip install -r requirements.txt

# Verify vLLM installation
python -c "import vllm; print('vLLM installed successfully')"
```

### Step 2: Configure Environment

```bash
# Copy example configuration
cp .env.example .env

# Edit .env file
nano .env  # or use your preferred editor
```

**Required settings in `.env`:**
```env
# Generate a secure API key
API_KEY=your-secure-api-key-here

# Use vLLM for self-hosted models
LLM_PROVIDER=vllm

# vLLM configuration
VLLM_BASE_URL=http://localhost:8000/v1
VLLM_MODEL=hugging-quants/Meta-Llama-3.1-8B-Instruct-AWQ-INT4
```

**Generate API key:**
```bash
python -c "import secrets; print(secrets.token_urlsafe(32))"
```

### Step 3: Start Services

#### Option A: Using Startup Script (Recommended)

**Linux/Mac:**
```bash
chmod +x start_miner.sh
./start_miner.sh
```

**Windows:**
```cmd
start_miner.bat
```

#### Option B: Manual Start

**Terminal 1 - Start vLLM:**
```bash
python examples/quick_vllm.py
```

**Terminal 2 - Start Miner API:**
```bash
python run.py
```

### Step 4: Verify Services

**Check vLLM:**
```bash
curl http://localhost:8000/health
```

**Check Miner API:**
```bash
curl http://localhost:8001/health
```

**View API Documentation:**
Open http://localhost:8001/docs in your browser

## 🧪 Testing Your Miner

### Option 1: Gradio Test UI (Recommended)

```bash
python examples/gradio_test_ui.py
```

Then open http://localhost:7860 in your browser to test all endpoints interactively.

### Option 2: Command Line Testing

**Test `/health` endpoint:**
```bash
curl http://localhost:8001/health
```

**Test `/complete` endpoint:**
```bash
curl -X POST http://localhost:8001/complete \
  -H "Content-Type: application/json" \
  -H "X-API-Key: your-api-key-here" \
  -d '{
    "cid": "test-123",
    "task": "Answer the question",
    "input": [{"user_query": "What is the capital of France?"}],
    "use_conversation_history": true,
    "use_playbook": true
  }'
```

## 📝 Registration Process

### Step 1: Register on Bittensor Subnet 80

```bash
# Install Bittensor SDK
pip install bittensor

# Register your hotkey on subnet 80
btcli subnet register \
  --netuid 80 \
  --wallet.name your_wallet_name \
  --wallet.hotkey default
```

> **Note**: Registration requires a small TAO fee (recycled). You do NOT need to stake TAO as a miner.

### Step 2: Generate Signed Credentials

```bash
python encrypt.py \
  --name your_wallet_name \
  --api-url https://your-miner-public-url.com \
  --token your-api-key-from-env \
  --output signed_credentials.txt
```

This will:
- Prompt for your wallet password
- Create cryptographic signature using your coldkey
- Generate `signed_credentials.txt` with your credentials

### Step 3: Submit Registration

1. Go to the registration portal:
   **https://huggingface.co/spaces/agent-builder/miner-registration-system**

2. Open `signed_credentials.txt` and copy its contents

3. Paste into the registration form and submit

The orchestrator will:
- ✅ Verify signature against your wallet address
- ✅ Test connectivity to your API
- ✅ Validate `/health` and `/capabilities` endpoints
- ✅ Register your miner if all checks pass

## 🔧 Configuration Details

### vLLM Configuration

The `quick_vllm.py` script uses these settings:
- **Model**: `hugging-quants/Meta-Llama-3.1-8B-Instruct-AWQ-INT4`
- **Port**: 8000
- **Max Context Length**: 8192 tokens
- **GPU Memory**: 90% utilization
- **Quantization**: AWQ (4-bit)

### Miner API Configuration

Key settings in `.env`:
- **Port**: 8001 (default)
- **Host**: 0.0.0.0 (listen on all interfaces)
- **Max Tokens**: 4000
- **Temperature**: 0.7
- **Max Conversation Messages**: 10

### GPU Memory Requirements

| Model | VRAM Required |
|-------|--------------|
| Meta-Llama-3.1-8B-Instruct-AWQ-INT4 | 4-5 GB |
| Meta-Llama-3.1-8B (full precision) | 16 GB |
| Meta-Llama-3.2-3B | 6-8 GB |

## 🌐 Deployment

### Local Development

For local testing, use:
- `HOST=0.0.0.0` (accessible from network)
- `PORT=8001` (default)

### Production Deployment

For production, consider:

1. **Use a reverse proxy** (nginx, Caddy):
   ```nginx
   server {
       listen 80;
       server_name your-miner.com;
       
       location / {
           proxy_pass http://localhost:8001;
           proxy_set_header Host $host;
           proxy_set_header X-Real-IP $remote_addr;
       }
   }
   ```

2. **Enable SSL/TLS** (Let's Encrypt, Cloudflare)

3. **Use process manager** (systemd, supervisor, PM2):
   ```ini
   [program:miner-api]
   command=python /path/to/run.py --production
   directory=/path/to/sample-miner-api
   autostart=true
   autorestart=true
   ```

4. **Monitor logs**:
   ```bash
   tail -f vllm.log
   tail -f miner.log
   ```

## 🔍 Monitoring

### Health Checks

**vLLM Health:**
```bash
curl http://localhost:8000/health
```

**Miner API Health:**
```bash
curl http://localhost:8001/health
```

**Capabilities:**
```bash
curl -H "X-API-Key: your-api-key" http://localhost:8001/capabilities
```

### Logs

- **vLLM logs**: Check console output or `vllm.log`
- **Miner API logs**: Check console output
- **Database**: `./data/miner_api.db`

## 🐛 Troubleshooting

### vLLM Issues

**Problem**: vLLM fails to start
- **Solution**: Check CUDA installation and GPU availability
  ```bash
  nvidia-smi
  python -c "import torch; print(torch.cuda.is_available())"
  ```

**Problem**: Out of memory errors
- **Solution**: Reduce `GPU_MEMORY_UTILIZATION` in `quick_vllm.py` or use a smaller model

**Problem**: Model download fails
- **Solution**: Check internet connection and Hugging Face access
  ```bash
  huggingface-cli login  # If model requires authentication
  ```

### Miner API Issues

**Problem**: API key errors
- **Solution**: Verify `API_KEY` in `.env` matches the key used in requests

**Problem**: Connection to vLLM fails
- **Solution**: 
  - Verify vLLM is running: `curl http://localhost:8000/health`
  - Check `VLLM_BASE_URL` in `.env`
  - Check firewall settings

**Problem**: Database errors
- **Solution**: Ensure `./data/` directory exists and is writable
  ```bash
  mkdir -p data
  chmod 755 data
  ```

### Registration Issues

**Problem**: Signature verification fails
- **Solution**: 
  - Verify wallet name and password
  - Ensure wallet is registered on subnet 80
  - Check that coldkey is unlocked

**Problem**: API not reachable
- **Solution**:
  - Verify public URL is accessible
  - Check firewall/port forwarding
  - Ensure SSL certificate is valid (if using HTTPS)

## 📚 Additional Resources

- **Miner Documentation**: [`miner_docs.md`](./miner_docs.md)
- **API Reference**: [`README.md`](./README.md)
- **Bittensor Docs**: https://docs.bittensor.com
- **vLLM Docs**: https://docs.vllm.ai

## 🆘 Getting Help

- **GitHub Issues**: Report bugs or request features
- **Documentation**: Check role-specific README files
- **Security Issues**: Report privately (never share wallet keys publicly)

## ⚠️ Important Notes

1. **Security**: Never commit `.env` file or wallet keys to version control
2. **Performance**: Monitor GPU usage and adjust settings as needed
3. **Updates**: Keep dependencies updated for security and performance
4. **Backup**: Regularly backup your database and configuration files

---

**Ready to mine?** Follow the steps above and you'll be mining on Subnet 80 in no time! 🚀

