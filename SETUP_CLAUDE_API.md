# Setup Claude API - Hướng Dẫn Chi Tiết

## 🔑 Bước 1: Lấy API Key

### Cách nhanh nhất:
1. Vào: https://console.anthropic.com/account/keys
2. Nhấn **"Create Key"** hoặc **"Generate API Key"**
3. Copy API key (dạng: `sk-ant-...`)
4. ⚠️ **Lưu ý**: Không share key này với ai!

### Nếu chưa có account:
1. Vào: https://console.anthropic.com
2. Click **"Sign Up"**
3. Điền email + password
4. Xác nhận email
5. Sau đó làm theo steps 1-3 ở trên

---

## 📝 Bước 2: Setup Environment Variable

### Option 1: .env File (Dễ nhất - Recommended ✅)

```bash
# 1. Copy .env.example thành .env
cp /Users/tuanvm37/badminton_championship/.env.example \
   /Users/tuanvm37/badminton_championship/.env

# 2. Mở .env và edit
nano /Users/tuanvm37/badminton_championship/.env

# 3. Thay 'your-api-key-here' thành API key của bạn
# Ví dụ:
# ANTHROPIC_API_KEY=sk-ant-abc123def456...

# 4. Save: Ctrl+O, Enter, Ctrl+X

# 5. Verify (optional)
cat /Users/tuanvm37/badminton_championship/.env
```

**Advantages:**
- ✅ Dễ quản lý
- ✅ Không ảnh hưởng shell config
- ✅ Safe (thường add .env to .gitignore)
- ✅ Script tự động load

---

### Option 2: Shell Profile (Permanent)

```bash
# 1. Edit ~/.zshrc (macOS/Linux with zsh)
nano ~/.zshrc

# 2. Thêm dòng này ở cuối file:
export ANTHROPIC_API_KEY="sk-ant-your-api-key-here"

# 3. Save: Ctrl+O, Enter, Ctrl+X

# 4. Reload shell config
source ~/.zshrc

# 5. Verify
echo $ANTHROPIC_API_KEY
```

**Advantages:**
- ✅ Available across all projects
- ✅ Persistent (survive reboot)

**Disadvantages:**
- ⚠️ Changes shell config
- ⚠️ Be careful with .zshrc

---

### Option 3: Temporary (Current Session Only)

```bash
# Just export in terminal
export ANTHROPIC_API_KEY="sk-ant-your-api-key-here"

# Verify
echo $ANTHROPIC_API_KEY

# Note: Lost when you close terminal!
```

---

## ✅ Bước 3: Verify Setup

```bash
# Check if API key is set
echo $ANTHROPIC_API_KEY

# Should output: sk-ant-abc123...
# If empty, setup was unsuccessful
```

---

## 🚀 Bước 4: Test Script

```bash
# Go to project
cd /Users/tuanvm37/badminton_championship

# Make script executable (if needed)
chmod +x scripts/check-tokens.sh

# Test the script
./scripts/check-tokens.sh test "Xin chào Claude!"

# If successful, you should see:
# ✅ API Call Successful!
# Input Tokens: ...
# Output Tokens: ...
```

---

## 🐛 Troubleshooting

### ❌ "ANTHROPIC_API_KEY not set"

```bash
# 1. Check if .env exists
ls -la /Users/tuanvm37/badminton_championship/.env

# 2. If not, create it
cp /Users/tuanvm37/badminton_championship/.env.example \
   /Users/tuanvm37/badminton_championship/.env

# 3. Edit and add API key
nano /Users/tuanvm37/badminton_championship/.env

# 4. Try again
./scripts/check-tokens.sh stats
```

### ❌ "Permission denied"

```bash
# Make scripts executable
chmod +x /Users/tuanvm37/badminton_championship/scripts/*.sh
chmod +x /Users/tuanvm37/badminton_championship/scripts/*.py
```

### ❌ "API Error: Invalid API Key"

```bash
# 1. Check API key format
cat /Users/tuanvm37/badminton_championship/.env | grep ANTHROPIC

# 2. Verify it starts with 'sk-ant-'
# 3. Get new key from: https://console.anthropic.com/account/keys
# 4. Update .env file
nano /Users/tuanvm37/badminton_championship/.env
```

### ❌ "anthropic package not installed"

```bash
# Install it
pip install anthropic

# Or with pip3
pip3 install anthropic

# Verify
python3 -c "import anthropic; print('OK')"
```

---

## 🔐 Security Best Practices

### ✅ DO:
- ✅ Keep API key private
- ✅ Add .env to .gitignore
- ✅ Use .env.example as template
- ✅ Rotate keys periodically
- ✅ Use environment variables

### ❌ DON'T:
- ❌ Commit .env to git
- ❌ Share API key in messages/chat
- ❌ Hardcode key in scripts
- ❌ Post key in logs/errors
- ❌ Use same key for multiple projects

---

## 📁 File Structure

```
badminton_championship/
├── .env                          # ← Your API key (NOT in git)
├── .env.example                  # ← Template (safe to commit)
└── scripts/
    ├── check-tokens.sh           # ← Main script
    ├── check_claude_token_usage.py
    └── README.md
```

---

## 🎯 Example Setup

```bash
# Complete setup from scratch
cd /Users/tuanvm37/badminton_championship

# 1. Create .env
cp .env.example .env

# 2. Edit (assuming your key is sk-ant-xyz123)
# Option A: Using nano
# nano .env
# [Edit and save]

# Option B: Using echo (one-liner)
echo 'ANTHROPIC_API_KEY=sk-ant-xyz123...' > .env

# 3. Verify
cat .env

# 4. Test
./scripts/check-tokens.sh test "Badminton championship app"

# 5. Check stats
./scripts/check-tokens.sh stats
```

---

## 📚 References

- Anthropic Console: https://console.anthropic.com
- API Documentation: https://docs.anthropic.com
- API Keys Page: https://console.anthropic.com/account/keys
- Pricing: https://www.anthropic.com/pricing

---

## 💬 Got Issues?

1. **Check logs**: `./scripts/check-tokens.sh test`
2. **Verify API key**: `echo $ANTHROPIC_API_KEY`
3. **Check .env file**: `cat .env`
4. **Validate format**: Key should start with `sk-ant-`

---

**Status**: ✅ Ready to use  
**Last Updated**: 2026-05-21
