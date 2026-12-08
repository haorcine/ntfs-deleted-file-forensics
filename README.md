
# NTFS Deleted File Forensics

Nghiên cứu thực nghiệm kết hợp nhiều nguồn dấu vết NTFS để phân loại tệp đã xóa và phát hiện hành vi xóa an toàn.

## Mục tiêu nghiên cứu

- Xây dựng bộ dữ liệu tệp mẫu trên NTFS.
- Thực hiện các kịch bản xóa tệp có kiểm soát.
- Thu thập và phân tích nhiều nguồn dấu vết pháp chứng.
- Xây dựng công cụ gán nhãn kết hợp.
- Đánh giá kết quả thực nghiệm.

## Môi trường

- Windows 11 Enterprise
- Oracle VirtualBox
- SIFT Workstation
- Eraser
- SDelete
- Python

## Cấu trúc repository

- `environment/`: cấu hình môi trường.
- `data-gen/`: script tạo dữ liệu.
- `labeler/`: công cụ gán nhãn.
- `runs/`: nhật ký thực nghiệm.
- `analysis/`: notebook và biểu đồ.
- `tests/`: kiểm thử.
- `docs/`: báo cáo và tài liệu.

## Dữ liệu thực nghiệm

Ảnh đĩa không được lưu trực tiếp trong repository.

## Thành viên

Cập nhật danh sách thành viên tại đây.

## Giới hạn nghiên cứu

- Hệ thống tệp NTFS.
- Môi trường Windows và máy ảo.
- Dữ liệu thực nghiệm được kiểm soát.
