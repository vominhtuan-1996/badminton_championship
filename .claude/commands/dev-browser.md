# Dev Browser

Khởi động Flutter web app trên Chrome và mở Flutter DevTools.

## Input
- `$ARGUMENTS` - tuỳ chọn: `web` (default) | `clean` (chạy flutter clean trước)

## Instructions

1. Xác định thư mục app:
   ```
   /Users/tuanvm37/badminton_championship/clients/mobile_app
   ```

2. Nếu `$ARGUMENTS` là `clean`, chạy trước:
   ```bash
   cd clients/mobile_app && fvm flutter clean && fvm flutter pub get
   ```

3. Chạy Flutter trên Chrome ở background, **cố định port 3000** (để OAuth redirect hoạt động):
   ```bash
   cd /Users/tuanvm37/badminton_championship/clients/mobile_app
   fvm flutter run -d chrome --web-port=3000 > /tmp/flutter_dev_output.txt 2>&1 &
   echo $! > /tmp/flutter_dev_pid.txt
   ```

4. Chờ DevTools URL xuất hiện trong output (poll mỗi 2 giây, tối đa 90 giây):
   ```bash
   until grep -q 'DevTools debugger' /tmp/flutter_dev_output.txt 2>/dev/null; do
     sleep 2
   done
   ```

5. Extract các URLs từ output:
   ```bash
   APP_URL=$(grep -o 'http://localhost:[0-9]*' /tmp/flutter_dev_output.txt | head -1)
   DEVTOOLS_URL=$(grep -o 'http://127\.0\.0\.1:[0-9]*?uri=http[^ ]*' /tmp/flutter_dev_output.txt | head -1)
   VM_URL=$(grep -o 'ws://127\.0\.0\.1:[0-9]*/[^ ]*' /tmp/flutter_dev_output.txt | head -1)
   ```

6. Mở Chrome với cả 2 tab:
   ```bash
   open -a "Google Chrome" "$APP_URL"
   sleep 1
   open "$DEVTOOLS_URL"
   ```

7. Hiển thị kết quả cho user theo format:
   ```
   ✓ Flutter Web đang chạy

   App        → http://localhost:XXXX
   DevTools   → http://127.0.0.1:XXXX?uri=...
   VM Service → ws://127.0.0.1:XXXX/...

   Lệnh hot reload (trong terminal gốc):
     r  → Hot Reload
     R  → Hot Restart
     q  → Quit
   ```

## Quy tắc
- Dùng `fvm flutter` nếu fvm có, fallback sang `flutter` nếu không
- Nếu build thất bại, hiển thị 20 dòng cuối của output để debug
- Nếu Chrome không mở được, hiển thị URL để user tự mở
- Không kill process Flutter khi command kết thúc — app tiếp tục chạy
- PID được lưu tại `/tmp/flutter_dev_pid.txt` để có thể dừng sau: `kill $(cat /tmp/flutter_dev_pid.txt)`
