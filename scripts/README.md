# Scripts - Badminton Championship

Folder này chứa các utility scripts để giúp phát triển dự án.

## 📊 Claude Token Usage Checker

Script kiểm tra và monitor sử dụng token của Claude API.

### Cài Đặt

```bash
# 1. Cài đặt thư viện Anthropic
pip install anthropic

# 2. Set API key
export ANTHROPIC_API_KEY="sk-ant-..."

# 3. Hoặc thêm vào ~/.zshrc hoặc ~/.bash_profile
echo 'export ANTHROPIC_API_KEY="sk-ant-..."' >> ~/.zshrc
source ~/.zshrc
```

### Sử Dụng

#### Cách 1: Shell Script (Dễ nhất)
```bash
# Kiểm tra token usage
./check-tokens.sh stats

# Test API call
./check-tokens.sh test "Xin chào Claude"

# Reset statistics
./check-tokens.sh reset
```

#### Cách 2: Python trực tiếp
```bash
# Kiểm tra token usage
python3 check_claude_token_usage.py stats

# Test API call
python3 check_claude_token_usage.py test "Your prompt here"

# Export to JSON
python3 check_claude_token_usage.py json
```

### Commands

#### `test [prompt] [model]`
Thực hiện test API call và theo dõi token usage.

```bash
# Test với prompt mặc định
./check-tokens.sh test

# Test với custom prompt
./check-tokens.sh test "Giải thích cầu lông"

# Test với model khác
./check-tokens.sh test "Hello" claude-sonnet-4-6
```

#### `stats`
Hiển thị thống kê token usage.

```bash
./check-tokens.sh stats
```

Kết quả:
```
============================================================
📊 CLAUDE API TOKEN USAGE STATISTICS
============================================================

📈 Overall Statistics:
   Total Requests: 5
   Total Tokens Used: 2,345
   ├─ Input Tokens: 1,200
   └─ Output Tokens: 1,145

📝 Average Per Request:
   Input Tokens: 240.0
   Output Tokens: 229.0
   Total Tokens: 469.0

⏱️  Last 5 Requests:
   1. [14:30:45] 234 tokens - Giải thích cầu lông...
   2. [14:25:12] 512 tokens - Viết code login form...
```

#### `reset`
Reset tất cả token usage statistics (yêu cầu xác nhận).

```bash
./check-tokens.sh reset
```

#### `json`
Xuất statistics dưới dạng JSON.

```bash
./check-tokens.sh json

# Export to file
./check-tokens.sh json > token_stats.json
```

Output:
```json
{
  "total_requests": 5,
  "total_input_tokens": 1200,
  "total_output_tokens": 1145,
  "total_tokens": 2345,
  "average_input_tokens": 240.0,
  "average_output_tokens": 229.0,
  "average_total_tokens": 469.0
}
```

### Output Files

#### `claude_token_usage.json`
File lưu trữ lịch sử token usage. Được tạo tự động.

Cấu trúc:
```json
{
  "total_input_tokens": 1200,
  "total_output_tokens": 1145,
  "total_requests": 5,
  "last_updated": "2026-05-21T14:35:22.123456",
  "history": [
    {
      "timestamp": "2026-05-21T14:30:45.123456",
      "model": "claude-opus-4-7",
      "input_tokens": 150,
      "output_tokens": 84,
      "total_tokens": 234,
      "prompt_preview": "Giải thích cầu lông là gì?..."
    }
  ]
}
```

### Các Models Có Sẵn

```
- claude-opus-4-7         (Mạnh nhất, đắt nhất)
- claude-sonnet-4-6       (Cân bằng)
- claude-haiku-4-5-20251001 (Nhanh, rẻ)
```

### Troubleshooting

#### ❌ "ANTHROPIC_API_KEY not set"
```bash
export ANTHROPIC_API_KEY="sk-ant-..."
```

#### ❌ "anthropic package not installed"
```bash
pip install anthropic
```

#### ❌ "Permission denied"
```bash
chmod +x check-tokens.sh check_claude_token_usage.py
```

#### ❌ "API Error"
- Kiểm tra API key còn hợp lệ
- Kiểm tra kết nối internet
- Kiểm tra rate limits

### Các Tính Năng

✅ Track token usage per API call  
✅ Save history to JSON file  
✅ Display statistics in nice format  
✅ Support multiple Claude models  
✅ Average calculation  
✅ Last 5 requests display  
✅ Export to JSON format  
✅ Reset functionality  

### Ví Dụ Workflow

```bash
# 1. Check hiện tại token usage
./check-tokens.sh stats

# 2. Test API call với prompt tùy chỉnh
./check-tokens.sh test "Write Flutter login form code"

# 3. Check lại stats
./check-tokens.sh stats

# 4. Export to file cho report
./check-tokens.sh json > token_report_$(date +%Y%m%d).json

# 5. Xem lịch sử
cat claude_token_usage.json | python3 -m json.tool
```

### Performance Tips

1. **Batch requests** - Gộp nhiều prompts thành 1
2. **Reuse context** - Dùng conversation history thay vì tạo mới
3. **Monitor regularly** - Check stats thường xuyên
4. **Choose right model** - Dùng Haiku cho simple tasks

### Support

Có vấn đề? Check:
1. API key có chính xác không?
2. Anthropic package có install không?
3. Internet connection có bình thường không?
4. API rate limits có exceed không?

---

**Last Updated**: 2026-05-21  
**Created by**: Claude  
**Status**: ✅ Active
