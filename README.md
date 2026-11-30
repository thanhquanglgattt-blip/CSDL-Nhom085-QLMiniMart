Bạn có thể đặt nội dung sau vào file **`README.md` ở thư mục gốc** của repo:

```markdown
# CSDL Nhóm 085 – Quản lý siêu thị mini

Bài tập xây dựng cơ sở dữ liệu quản lý bán hàng cho siêu thị mini trên SQL Server, gồm mô hình dữ liệu, dữ liệu mẫu, truy vấn nghiệp vụ và phần minh họa sao lưu – phục hồi CSDL.

## Nội dung

### Phần 1: Quản lý siêu thị mini

CSDL `QL_MiniMart` gồm 6 bảng:

| Bảng | Chức năng |
|---|---|
| `LOAISANPHAM` | Lưu loại sản phẩm |
| `SANPHAM` | Lưu sản phẩm, giá bán và số lượng tồn |
| `KHACHHANG` | Lưu thông tin khách hàng và điểm tích lũy |
| `NHANVIEN` | Lưu thông tin nhân viên |
| `HOADON` | Lưu hóa đơn bán hàng |
| `CHITIETHOADON` | Lưu các sản phẩm trong từng hóa đơn |

Các bảng sử dụng khóa chính, khóa ngoại và ràng buộc dữ liệu. Repo có 15 truy vấn minh họa lọc dữ liệu, kết bảng, thống kê, truy vấn con và `NOT EXISTS`.

### Phần 2: Sao lưu và phục hồi

Script demo Chương 22 minh họa:

- Ghi log giao tác (WAL) và hoàn tác bằng `ROLLBACK`.
- Quan sát bản ghi log của `CHECKPOINT`.
- Tạo full backup và log backup.
- Phục hồi CSDL sau tình huống xóa bảng mô phỏng.

**Demo được thực hiện trên CSDL bản sao `QL_MiniMart_DemoKhoa`, không chủ động xóa bảng trong CSDL gốc.**

## Cấu trúc thư mục

```text
BaoCao_TongHop/
├── BaoCao_Phan1_QL_MiniMart.docx
├── BaoCao_Phan1_QL_MiniMart.pdf
├── Nhom085_BaoCao_Chuong22.docx
├── Nhom085_BaoCao_Chuong22.pdf
└── Nhom085_Slides_Chuong22.pptx

Phan1_ThucHanh_QL_MiniMart/
├── MoHinh_CSDL/
├── Anh_KetQua_TruyVan/
└── Sql_Scripts/
    ├── 00_FullScript_Tested.sql
    ├── 01_CreateTables.sql
    ├── 02_InsertData.sql
    └── 03_Queries.sql

Phan2_LyThuyet_Chuong22_Recovery/
└── Demo_SQLServer/
    ├── 04_Demo_Chapter22.sql
    ├── HUONG_DAN_CHAY.txt
    └── Anh_Demo_Phan2/
```

## Yêu cầu môi trường

- SQL Server 2016 trở lên và SQL Server Management Studio (SSMS).
- Tài khoản có quyền tạo CSDL, tạo bảng. Để chạy demo Phần 2, tài khoản cần thêm quyền sao lưu và phục hồi CSDL.
- Dịch vụ SQL Server cần có quyền đọc/ghi tại thư mục lưu file backup.

## Hướng dẫn chạy

### Cách 1: Chạy từng script

Mở các file trong SSMS và chạy theo đúng thứ tự:

1. `Phan1_ThucHanh_QL_MiniMart/Sql_Scripts/01_CreateTables.sql`
2. `Phan1_ThucHanh_QL_MiniMart/Sql_Scripts/02_InsertData.sql`
3. `Phan1_ThucHanh_QL_MiniMart/Sql_Scripts/03_Queries.sql`

### Cách 2: Chạy script tổng hợp

Chạy `Phan1_ThucHanh_QL_MiniMart/Sql_Scripts/00_FullScript_Tested.sql` để tạo bảng, nạp dữ liệu mẫu và thực hiện 15 truy vấn trong một file.

**Chỉ chọn một trong hai cách trên.** Script tạo bảng và nạp dữ liệu mẫu có kiểm tra dữ liệu đã tồn tại, nên không dùng để chạy lặp trên cùng CSDL.

### Chạy demo sao lưu – phục hồi

1. Hoàn thành phần tạo CSDL `QL_MiniMart` trước.
2. Mở `Phan2_LyThuyet_Chuong22_Recovery/Demo_SQLServer/04_Demo_Chapter22.sql` trong SSMS.
3. Nếu cần, sửa biến `@ThuMucBackup` thành đường dẫn thư mục backup có sẵn trên **máy chạy SQL Server**.
4. Chạy **toàn bộ file trong cùng một cửa sổ truy vấn**. Không tách các khối `GO` sang những phiên kết nối khác vì script sử dụng bảng tạm.
5. Xem các mốc kết quả từ `00_CHUAN_BI` đến `12_KET_LUAN`.

Hướng dẫn chi tiết và ảnh kết quả nằm trong thư mục `Phan2_LyThuyet_Chuong22_Recovery/Demo_SQLServer/`.

## Lưu ý

- `TongTien` trong dữ liệu mẫu được tính từ các dòng chi tiết hóa đơn khi nạp dữ liệu. Các script hiện tại chưa tự động cập nhật tổng tiền và tồn kho khi phát sinh giao dịch bán hàng mới.
- Demo phục hồi tạo file `.bak`, `.trn` và CSDL bản sao; hãy kiểm tra quyền truy cập và dung lượng trống trước khi chạy.
- Các file báo cáo, slide, sơ đồ CSDL và ảnh kết quả có sẵn trong những thư mục tương ứng để đối chiếu với script.
```
