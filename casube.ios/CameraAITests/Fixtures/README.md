# Ảnh mẫu cho benchmark

`PoseDetectorBenchmarks` chạy Vision trên mọi ảnh `.jpg/.jpeg/.png/.heic` trong thư mục này
(thư mục được đồng bộ vào target test, ảnh tự vào bundle). Không có ảnh → benchmark tự `XCTSkip`.

- Nên có: 1 người toàn thân, 1 người nửa người, 1 cận cảnh, 2 người, nhóm ≥ 3 người;
  ảnh chụp dọc từ điện thoại (khoảng 12 MP), có cả ảnh thiếu sáng.
- Chỉ dùng ảnh bạn có quyền dùng. Ảnh lớn làm repo nặng — cân nhắc giữ ngoài git
  (thêm vào `.gitignore` cục bộ) nếu chỉ đo trên máy mình.
