# Thỏ thủ quỹ / Bunny Ledger
App iPhone bọc giao diện web (thư mục Web) + hành động Phím tắt "Thêm giao dịch từ thông báo".
Tên app tự đổi theo ngôn ngữ máy (tiếng Việt: Thỏ thủ quỹ; tiếng Anh và mọi ngôn ngữ khác: Bunny Ledger). Icon có 3 bản: sáng, tối, phủ màu.
Dựng IPA: tab Actions, Build IPA, Run workflow, tải artifact ThoThuQuy-ipa.

## Dữ liệu và đồng bộ
- Thông báo ngân hàng vào app trực tiếp qua Phím tắt, không còn Telegram / Cloudflare / thông báo 0h.
- Sao lưu và đồng bộ 2 máy chỉ qua Google Sheet (Apps Script), cài ở Tài khoản, mục "Đồng bộ 2 máy & sao lưu Google Sheet".
  - Máy chính: nhận thông báo, tự đẩy dữ liệu lên Sheet (mở app + sau mỗi lần thêm/sửa), ghi đè các máy phụ.
  - Máy phụ: chỉ xem báo cáo / tìm giao dịch, tự lấy dữ liệu mới từ Sheet khi mở app, không bao giờ ghi lên Sheet.
- Nút Backup xuất file JSON qua bảng chia sẻ của iOS (Lưu vào Tệp...). File backup không chứa link/token Sheet.
