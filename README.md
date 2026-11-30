
# CSDL Nhóm 085 – Quản lý siêu thị mini

Đồ án môn Cơ sở dữ liệu xây dựng hệ thống quản lý bán hàng cho siêu thị mini trên **SQL Server**. Repository gồm mô hình dữ liệu, các script SQL, báo cáo, kết quả truy vấn và phần demo về sao lưu – phục hồi cơ sở dữ liệu.

## Tổng quan

Cơ sở dữ liệu `QL_MiniMart` quản lý 6 nhóm thông tin chính:

| Bảng | Nội dung |
|---|---|
| `LOAISANPHAM` | Phân loại sản phẩm |
| `SANPHAM` | Thông tin sản phẩm, giá bán và tồn kho |
| `KHACHHANG` | Thông tin khách hàng và điểm tích lũy |
| `NHANVIEN` | Thông tin nhân viên |
| `HOADON` | Thông tin hóa đơn |
| `CHITIETHOADON` | Các sản phẩm thuộc từng hóa đơn |

Mô hình sử dụng khóa chính, khóa ngoại và các ràng buộc dữ liệu để thể hiện mối quan hệ giữa các bảng.

## Nội dung thực hiện

### 1. Thiết kế và truy vấn cơ sở dữ liệu

- Xây dựng sơ đồ ERD và mô hình quan hệ.
- Tạo cơ sở dữ liệu, bảng và các ràng buộc.
- Nạp dữ liệu mẫu phục vụ kiểm tra.
- Thực hiện **15 truy vấn** về tìm kiếm, thống kê và phân tích dữ liệu bán hàng.
- Lưu ảnh kết quả truy vấn để đối chiếu.

### 2. Demo sao lưu và phục hồi

Phần demo Chương 22 trên SQL Server minh họa:

- WAL, log giao tác và `ROLLBACK`.
- `CHECKPOINT`.
- Full backup và log backup.
- Phục hồi dữ liệu sau một sự cố mô phỏng.

Demo sử dụng **cơ sở dữ liệu bản sao** `QL_MiniMart_DemoKhoa` để trình bày các thao tác phục hồi.

## Cấu trúc repository

```text
BaoCao_TongHop/
├── BaoCao_Phan1_QL_MiniMart.docx
├── BaoCao_Phan1_QL_MiniMart.pdf
├── Nhom085_BaoCao_Chuong22.docx
├── Nhom085_BaoCao_Chuong22.pdf
└── Nhom085_Slides_Chuong22.pptx

Phan1_ThucHanh_QL_MiniMart/
├── MoHinh_CSDL/                 # Sơ đồ ERD và mô hình quan hệ
├── Anh_KetQua_TruyVan/          # Ảnh kết quả 15 truy vấn
└── Sql_Scripts/
    ├── 00_FullScript_Tested.sql # Script tổng hợp
    ├── 01_CreateTables.sql     # Tạo CSDL và các bảng
    ├── 02_InsertData.sql       # Nạp dữ liệu mẫu
    └── 03_Queries.sql          # 15 truy vấn

Phan2_LyThuyet_Chuong22_Recovery/
└── Demo_SQLServer/
    ├── 04_Demo_Chapter22.sql   # Script demo sao lưu – phục hồi
    ├── HUONG_DAN_CHAY.txt      # Hướng dẫn chạy demo
    └── Anh_Demo_Phan2/         # Ảnh kết quả demo
```

## Cách chạy

### Yêu cầu

- SQL Server 2016 trở lên.
- SQL Server Management Studio (SSMS).
- Tài khoản có quyền phù hợp để tạo cơ sở dữ liệu, sao lưu và phục hồi khi chạy phần demo.

### Phần 1: Quản lý siêu thị mini

Mở SSMS và chạy lần lượt:

1. `01_CreateTables.sql`
2. `02_InsertData.sql`
3. `03_Queries.sql`

Hoặc chạy **`00_FullScript_Tested.sql`** để thực hiện cả ba bước trong một file. Chọn **một** trong hai cách chạy.

### Phần 2: Demo sao lưu – phục hồi

1. Chạy Phần 1 để có cơ sở dữ liệu `QL_MiniMart`.
2. Mở `04_Demo_Chapter22.sql` trong SSMS.
3. Nếu cần, chỉnh biến `@ThuMucBackup` thành thư mục lưu backup trên máy chạy SQL Server.
4. Chạy toàn bộ script **trong cùng một cửa sổ truy vấn**.
5. Theo dõi các mốc kết quả từ `00_CHUAN_BI` đến `12_KET_LUAN`.

Xem thêm `HUONG_DAN_CHAY.txt` và thư mục `Anh_Demo_Phan2/` để đối chiếu kết quả.

## Tài liệu và kết quả

- **Báo cáo, slide:** `BaoCao_TongHop/`
- **ERD và mô hình quan hệ:** `Phan1_ThucHanh_QL_MiniMart/MoHinh_CSDL/`
- **Ảnh kết quả truy vấn:** `Phan1_ThucHanh_QL_MiniMart/Anh_KetQua_TruyVan/`
- **Ảnh demo phục hồi:** `Phan2_LyThuyet_Chuong22_Recovery/Demo_SQLServer/Anh_Demo_Phan2/`
