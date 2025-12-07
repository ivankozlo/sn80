# Quick Start Guide - Mining on Subnet 80

## 🚀 5-Minute Setup

### 1. Install Dependencies
```bash
cd sample-miner-api
pip install -r requirements.txt
```

### 2. Configure Environment
```bash
# Copy template
cp env.template .env

# Generate API key
python -c "import secrets; print(secrets.token_urlsafe(32))"

# Edit .env and set:
# - API_KEY (paste the generated key)
# - LLM_PROVIDER=vllm
# - VLLM_BASE_URL=http://localhost:8000/v1
# - VLLM_MODEL=hugging-quants/Meta-Llama-3.1-8B-Instruct-AWQ-INT4
```

### 3. Start Services

**Linux/Mac:**
```bash
chmod +x start_miner.sh
./start_miner.sh
```

**Windows:**
```cmd
start_miner.bat
```

**Manual (two terminals):**
```bash
# Terminal 1: Start vLLM
python examples/quick_vllm.py

# Terminal 2: Start Miner API
python run.py
```

### 4. Test Your Miner
```bash
# Test health
curl http://localhost:8001/health

# Test with Gradio UI
python examples/gradio_test_ui.py
# Open http://localhost:7860
```

### 5. Register Your Miner

```bash
# 1. Register on Bittensor Subnet 80
btcli subnet register --netuid 80 --wallet.name your_wallet --wallet.hotkey default

# 2. Generate signed credentials
python encrypt.py \
  --name your_wallet \
  --api-url https://your-public-url.com \
  --token your-api-key-from-env \
  --output signed_credentials.txt

# 3. Submit to registration portal
# Go to: https://huggingface.co/spaces/agent-builder/miner-registration-system
# Paste contents of signed_credentials.txt
```

## ✅ Required Endpoints (All Implemented)

- ✅ `POST /complete` - Main completion endpoint
- ✅ `POST /refine` - Output refinement
- ✅ `POST /feedback` - Output analysis
- ✅ `POST /human_feedback` - User feedback processing
- ✅ `POST /summary` - Summarization
- ✅ `POST /aggregate` - Majority voting
- ✅ `POST /internet_search` - Web search (template)
- ✅ `GET /health` - Health check
- ✅ `GET /capabilities` - Miner metadata
- ✅ `GET /conversations` - List conversations
- ✅ `GET /conversations/{cid}` - Get conversation
- ✅ `DELETE /conversations/{cid}` - Delete conversation
- ✅ `GET /playbook/{cid}` - Get playbook
- ✅ `GET /playbook/{cid}/context` - Get playbook context

## 📚 Full Documentation

- **Setup Guide**: [`SETUP_GUIDE.md`](./SETUP_GUIDE.md)
- **Miner Docs**: [`miner_docs.md`](./miner_docs.md)
- **API Reference**: [`README.md`](./README.md)

## 🔧 Configuration

Key settings in `.env`:
- `LLM_PROVIDER=vllm` - Use self-hosted vLLM
- `VLLM_BASE_URL=http://localhost:8000/v1` - vLLM server URL
- `VLLM_MODEL=hugging-quants/Meta-Llama-3.1-8B-Instruct-AWQ-INT4` - AWQ model
- `API_KEY=...` - Your secure API key

## 🐛 Troubleshooting

**vLLM not starting?**
- Check GPU: `nvidia-smi`
- Check CUDA: `python -c "import torch; print(torch.cuda.is_available())"`

**API connection errors?**
- Verify vLLM is running: `curl http://localhost:8000/health`
- Check `VLLM_BASE_URL` in `.env`

**Registration fails?**
- Verify wallet is registered on subnet 80
- Check API is publicly accessible
- Verify signature in `signed_credentials.txt`

---

**Ready to mine!** 🎉

