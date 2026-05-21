# Claude Code Custom Commands

Custom commands cho dự án Badminton Championship.

## 📊 `/check-tokens` - Claude API Token Usage Checker

Kiểm tra và monitor sử dụng token của Claude API.

### Usage

```bash
/check-tokens [command] [args]
```

### Commands

#### `stats`
Hiển thị thống kê token usage.

```
/check-tokens stats
```

Output:
```
============================================================
📊 CLAUDE API TOKEN USAGE STATISTICS
============================================================

📈 Overall Statistics:
   Total Requests: 5
   Total Tokens Used: 2,345
   ├─ Input Tokens: 1,200
   └─ Output Tokens: 1,145
```

---

#### `test [prompt] [model]`
Thực hiện test API call.

```
/check-tokens test
/check-tokens test "Your prompt"
/check-tokens test "Your prompt" claude-sonnet-4-6
```

---

#### `reset`
Reset tất cả statistics (yêu cầu xác nhận).

```
/check-tokens reset
```

---

#### `json`
Xuất statistics dưới dạng JSON.

```
/check-tokens json
```

---

#### `help`
Hiển thị help message.

```
/check-tokens help
```

---

### Examples

```
# Check current usage
/check-tokens stats

# Test API
/check-tokens test "Hello Claude"

# Test with specific model
/check-tokens test "Write Flutter code" claude-sonnet-4-6

# Export to JSON
/check-tokens json

# Reset statistics
/check-tokens reset

# Get help
/check-tokens help
```

---

### Output Files

- `claude_token_usage.json` - Token usage history

---

### Requirements

- `.env` file with `ANTHROPIC_API_KEY` set
- `anthropic` Python package installed

---

### File Locations

```
.claude/commands/check-tokens         ← Command script
scripts/check_claude_token_usage.py    ← Python implementation
.env                                  ← API key (not in git)
```

---

**Status**: ✅ Ready to use  
**Type**: Custom Command
