# Tái lập smoke test TSCH và kiểm tra chuyển profile

Ngày 15/12/2026. Mã mô phỏng và model ở commit `06c0ae934bf57dfc02fa3f85a2b5dbc6ca938038`. Không huấn luyện lại.

## Chạy từ bản clone sạch

Trên Linux amd64, dùng Bash, Git, GNU coreutils và Docker với quyền ghi thư mục đầu ra cho UID 1000. Cần mạng để tải các phụ thuộc khi build và chạy Gradle.

```bash
bash reproduction/run.sh
```

Runner lấy mã nguồn từ Git index bằng `git archive`. Hãy stage thay đổi cần thử trước khi chạy. Mỗi lần chạy tạo thư mục riêng `runs/reproduction-smoke.XXXXXXXX/`, in đường dẫn và lưu log build, ID image, danh sách gói, CSV và hai bản kiểm tra manifest. Docker mount `results/` chỉ đọc. Model là `results/training/trained_model/best_model.zip` với SHA-256 `98e68d4189af7265574cf68529a64ceb76d6383d20b0c807cd7730d0119386d6`.

[Dockerfile](../reproduction/Dockerfile) ghim Ubuntu 22.04 theo digest `sha256:b000e69a50ff940390233025e7a337fb8469b509e2334fa4d018ac30f3e18cdb`. [Lockfile](../reproduction/requirements-lock.txt) ràng buộc 68 phiên bản Python cho môi trường CPU, gồm PyTorch 2.8.0+cpu. Controller cài editable từ mã trong Git. Các gói apt chưa khóa phiên bản.

## Tiêu chí kiểm tra

[Smoke](../reproduction/smoke.sh) kiểm tra phụ thuộc, chạy hai module pytest, Gradle, trend seed 1 và mô phỏng Cooja với Mosquitto, seed 43 và `ELISE_MAX_CYCLES=320`.

[Bộ kiểm tra](../reproduction/check_profile_switch.py) đọc CSV mới theo tên cột. Mỗi hàng phải đúng seed và thứ tự, có `valid_cycle=True`, `wait_timeout=False` và độ dài slotframe thực tế khớp giá trị áp dụng. Chu kỳ 1–300 phải là Balanced (0.4, 0.3, 0.3), 301–320 là Delay (0.1, 0.8, 0.1). Trung vị slotframe 301–320 phải thấp hơn mức nhỏ nhất của 281–300 và độ dài cuối phải thấp hơn ở chu kỳ 301. Tiêu chí này loại dao động trong khoảng cũ.

## Kết quả

| Kiểm tra | Kết quả trên image dùng lockfile |
|---|---|
| Manifest SHA-256 trước và sau | PASS, 295/295 tệp mỗi lần, hai log giống nhau |
| Python 3.10 CPU | PASS, 68 phiên bản khớp lockfile và `pip check` thành công |
| Unit test | PASS, 11/11 trong `test_env_slotframe_controls.py` và `test_trend_sweep_completion.py` |
| Cooja | Build thành công với Gradle 7.5.1 và OpenJDK 17. Task test báo NO-SOURCE, không có test Java chạy |
| Trend seed 1 | PASS, 40/40 dòng hợp lệ, 29 độ dài slotframe khác nhau |
| Seed 43 | PASS, 320/320 chu kỳ hợp lệ, 0 timeout, chuyển profile đúng chu kỳ 301 |

Dữ liệu từ `long_run/output/seed_43/example.csv` của lần chạy mới trong Docker.

| Chu kỳ | Profile | α | β | δ | Slotframe thực tế |
|---|---|---:|---:|---:|---:|
| 300 | Balanced | 0.4 | 0.3 | 0.3 | 32 |
| 301 | Delay | 0.1 | 0.8 | 0.1 | 29 |
| 302 | Delay | 0.1 | 0.8 | 0.1 | 28 |
| 314–320 | Delay | 0.1 | 0.8 | 0.1 | 10 |

Trung vị slotframe giảm từ 30,5 (281–300) xuống 15 (301–320). Một lượt độc lập trên image smoke ban đầu cũng đạt 320/320, 0 timeout và đổi profile ở 301. Lượt đó slotframe tăng từ 29 lên 32 ở 301 rồi giảm về 10 ở 315. Vì vậy kiểm tra xét cả cửa sổ sau chuyển đổi. Hai lượt này chỉ kiểm chứng tích hợp cho seed 43.
