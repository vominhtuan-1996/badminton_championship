# ⚡ Quick Start - Claude Token Checker

## 30 Giây Setup

### 1️⃣ Lấy API Key
👉 https://console.anthropic.com/account/keys → Copy key (dạng `sk-ant-...`)

### 2️⃣ Thêm vào .env File
```bash
# Edit file .env
nano /Users/tuanvm37/badminton_championship/.env

# Thay dòng này:
# ANTHROPIC_API_KEY=sk-ant-

# Thành:
# ANTHROPIC_API_KEY=sk-ant-your-actual-key-here
```

### 3️⃣ Test
```bash
cd /Users/tuanvm37/badminton_championship/scripts
./check-tokens.sh test "Hello Claude!"
```

---

## 🎯 Commands

```bash
# Xem thống kê token
./check-tokens.sh stats

# Test API call
./check-tokens.sh test "Your prompt"

# Export JSON
./check-tokens.sh json

# Reset data
./check-tokens.sh reset
```

---

## 📝 .env File Location
```
/Users/tuanvm37/badminton_championship/.env
```

---

## ✅ Success Message
```
✅ API Call Successful!
Input Tokens: 45
Output Tokens: 128
Total Tokens: 173

📄 Response:
Hello! How can I help you today?
```

---

## ❌ If Error

### "ANTHROPIC_API_KEY not set"
→ Kiểm tra .env file có API key không

### "API Error: Invalid API Key"  
→ Lấy key mới từ https://console.anthropic.com/account/keys

### "anthropic not installed"
→ `pip install anthropic`

---

**Full Guide**: See `SETUP_CLAUDE_API.md`
