# ĐỒ ÁN MÔN HỌC: CƠ SỞ DỮ LIỆU
## Quản lý Hệ thống MiniMart & Nghiên cứu Chương 22: Phục hồi CSDL (Database Recovery)

**Trường:** Học viện Công nghệ Bưu chính Viễn thông – Cơ sở TP. Hồ Chí Minh (PTITHCM)  
**Môn học:** Cơ sở dữ liệu  
**Giảng viên hướng dẫn:** Nguyễn Thị Hải Tuyết 
**Lớp / Học kỳ:** D25CQAT02-N
**Nhóm thực hiện:** Nhóm 085

---

## 1. Danh sách thành viên & Phân công công việc

| STT | MSSV | Họ và tên | Vai trò / Nhiệm vụ chính | Mức độ đóng góp |
| :---: | :---: | :--- | :--- | :---: |
| 1 | `N25DCAT088` | `Vũ Đắc Lộc` | Nhóm trưởng, thiết kế ERD & Mô hình quan hệ, tổng hợp báo cáo | 100% |
| 2 | `N25DCAT085` | `Lê Đăng Khoa` | Viết script tạo bảng (`01`), dữ liệu mẫu (`02`) & kiểm thử | 100% |
| 3 | `N25DCAT091` | `Trương Đức Nguyên` | Viết 15 câu truy vấn nghiệp vụ (`03`) & chụp kết quả SSMS | 100% |
| 4 | `N25DCAT102` | `Phan Tuấn Tài` | Nghiên cứu lý thuyết Chương 22 & soạn Slide thuyết trình | 100% |
| 5 | `N25DCAT098` | `Lê Nguyễn Thanh Quang` | Xây dựng kịch bản & chạy Demo SQL Server (`04_Demo_Chapter22.sql`) | 100% |

---

## 2. Truy cập nhanh tài liệu nộp bài

Giảng viên có thể bấm trực tiếp vào các liên kết dưới đây để xem nhanh sản phẩm của nhóm trên trình duyệt:

- **Báo cáo Phần 1 – QL MiniMart (PDF – đọc trực tiếp không lỗi font):** [BaoCao_Phan1_QL_MiniMart.pdf](./BaoCao_TongHop/BaoCao_Phan1_QL_MiniMart.pdf)
- **Báo cáo Phần 1 – QL MiniMart (Word):** [BaoCao_Phan1_QL_MiniMart.docx](./BaoCao_TongHop/BaoCao_Phan1_QL_MiniMart.docx)
- **Báo cáo Phần 2 – Chương 22 Recovery (PDF):** [Nhom085_BaoCao_Chuong22.pdf](./BaoCao_TongHop/Nhom085_BaoCao_Chuong22.pdf)
- **Báo cáo Phần 2 – Chương 22 Recovery (Word):** [Nhom085_BaoCao_Chuong22.docx](./BaoCao_TongHop/Nhom085_BaoCao_Chuong22.docx)
- **Slide thuyết trình Chương 22 (Recovery):** [Nhom085_Slides_Chuong22.pptx](./BaoCao_TongHop/Nhom085_Slides_Chuong22.pptx)
- **SQL Script Phần 1 chạy hoàn chỉnh (1 file duy nhất):** [00_FullScript_Tested.sql](./Phan1_ThucHanh_QL_MiniMart/Sql_Scripts/00_FullScript_Tested.sql)
- **SQL Script Demo Chương 22:** [04_Demo_Chapter22.sql](./Phan2_LyThuyet_Chuong22_Recovery/Demo_SQLServer/04_Demo_Chapter22.sql)
- **Hướng dẫn chạy Demo Chương 22:** [HUONG_DAN_CHAY.txt](./Phan2_LyThuyet_Chuong22_Recovery/Demo_SQLServer/HUONG_DAN_CHAY.txt)

---

## 3. Nội dung đề tài

### Phần 1: Thực hành Xây dựng CSDL Quản lý MiniMart (`QL_MiniMart`)
Xây dựng cơ sở dữ liệu quản lý hoạt động bán hàng, nhập hàng và tồn kho cho cửa hàng tiện lợi MiniMart gồm **6 bảng quan hệ**, thiết lập chế độ phục hồi **`RECOVERY FULL`**, nhập dữ liệu mẫu tiếng Việt chuẩn và thực thi **15 câu truy vấn nghiệp vụ** (kết nối nhiều bảng, gom nhóm, truy vấn lồng, thống kê doanh thu/tồn kho...).

#### Sơ đồ Thực thể Kết hợp (ERD)
![Sơ đồ ERD MiniMart](./Phan1_ThucHanh_QL_MiniMart/MoHinh_CSDL/ERD_MiniMart.png)

#### Mô hình Quan hệ (6 bảng)
![Mô hình quan hệ 6 bảng](./Phan1_ThucHanh_QL_MiniMart/MoHinh_CSDL/MoHinhQuanHe.png)

> Xem toàn bộ 15 ảnh chụp kết quả thực thi truy vấn tại thư mục: [Anh_KetQua_TruyVan/](./Phan1_ThucHanh_QL_MiniMart/Anh_KetQua_TruyVan/)

---

### Phần 2: Lý thuyết & Thực nghiệm Chương 22 – Phục hồi CSDL (Database Recovery)
Trình bày cơ chế ghi nhật ký giao tác và phục hồi hệ thống khi xảy ra sự cố, kết hợp thực nghiệm trực tiếp trên **Microsoft SQL Server** qua 3 kịch bản:
1. **Write-Ahead Logging (WAL) & Cơ chế UNDO:** Theo dõi bản ghi nhật ký (`LSN`) trước và trong giao tác, sau đó mô phỏng quá trình hoàn tác (`ROLLBACK`) bằng Transaction Log.
2. **Checkpoint:** Minh họa tác động của lệnh `CHECKPOINT` lên Transaction Log nhằm đẩy các trang dữ liệu bẩn (Dirty Pages) xuống ổ đĩa và rút ngắn thời gian phục hồi.
3. **Backup & Restore sau sự cố:** Thực hiện sao lưu CSDL `QL_MiniMart`, thêm dữ liệu mới, giả lập sự cố xóa bảng và phục hồi toàn vẹn lại bảng cùng dữ liệu đã giao dịch.

> Xem 8 ảnh chụp kết quả từng kịch bản Demo tại thư mục: [Anh_Demo_Phan2/](./Phan2_LyThuyet_Chuong22_Recovery/Demo_SQLServer/Anh_Demo_Phan2/)

---

## 4. Cấu trúc thư mục dự án

```text
PTITHCM-CSDL-Nhom085-QLMiniMart/
├── README.md                                  # Trang chủ giới thiệu, phân công & hướng dẫn chạy SQL
├── BaoCao_TongHop/
│   ├── BaoCao_Phan1_QL_MiniMart.docx          # Báo cáo Phần 1 (Word)
│   ├── BaoCao_Phan1_QL_MiniMart.pdf           # Báo cáo Phần 1 (PDF)
│   ├── Nhom085_BaoCao_Chuong22.docx           # Báo cáo Phần 2 – Chương 22 (Word)
│   ├── Nhom085_BaoCao_Chuong22.pdf            # Báo cáo Phần 2 – Chương 22 (PDF)
│   └── Nhom085_Slides_Chuong22.pptx           # Slide thuyết trình nhóm
├── Phan1_ThucHanh_QL_MiniMart/
│   ├── Anh_KetQua_TruyVan/                    # 15 ảnh chụp kết quả truy vấn (1.png – 15.png)
│   ├── MoHinh_CSDL/
│   │   ├── ERD_MiniMart.png                   # Ảnh sơ đồ ERD
│   │   └── MoHinhQuanHe.png                   # Ảnh mô hình quan hệ 6 bảng
│   └── Sql_Scripts/
│       ├── 00_FullScript_Tested.sql           # Script gộp hoàn chỉnh chạy 1 lần
│       ├── 01_CreateTables.sql                # Tạo DB QL_MiniMart (RECOVERY FULL) & 6 bảng
│       ├── 02_InsertData.sql                  # Thêm dữ liệu mẫu tiếng Việt
│       └── 03_Queries.sql                     # 15 câu truy vấn nghiệp vụ
└── Phan2_LyThuyet_Chuong22_Recovery/
    └── Demo_SQLServer/
        ├── 04_Demo_Chapter22.sql              # Script demo: WAL/UNDO, Checkpoint, Backup/Restore
        ├── HUONG_DAN_CHAY.txt                 # Hướng dẫn chi tiết cách chạy kịch bản Demo
        └── Anh_Demo_Phan2/                    # 8 ảnh chụp kết quả Demo (01 – 08)
```

---

## 5. Hướng dẫn chạy SQL Scripts trên SQL Server (SSMS)

### Bước 1: Triển khai Phần 1 (`QL_MiniMart`)
Mở **SQL Server Management Studio (SSMS)** và chọn 1 trong 2 cách:
- **Cách 1 (Khuyên dùng – Chạy nhanh 1 lần):** Mở và thực thi toàn bộ file `Phan1_ThucHanh_QL_MiniMart/Sql_Scripts/00_FullScript_Tested.sql`.
- **Cách 2 (Chạy tuần tự từng file):**
  1. `01_CreateTables.sql` — Tạo cơ sở dữ liệu `QL_MiniMart` (chế độ `RECOVERY FULL`) và 6 bảng.
  2. `02_InsertData.sql` — Chèn dữ liệu mẫu.
  3. `03_Queries.sql` — Thực thi 15 câu truy vấn nghiệp vụ.

### Bước 2: Thực nghiệm Phần 2 (Demo Chương 22 – Recovery)
1. Đảm bảo đã chạy xong **Bước 1** để có sẵn CSDL `QL_MiniMart`.
2. Đọc hướng dẫn chuẩn bị đường dẫn thư mục sao lưu trong file `Phan2_LyThuyet_Chuong22_Recovery/Demo_SQLServer/HUONG_DAN_CHAY.txt`.
3. Mở file `04_Demo_Chapter22.sql` trên SSMS và **bôi đen chạy từng khối lệnh theo thứ tự** để quan sát Transaction Log (`LSN`), quá trình `UNDO`, `CHECKPOINT`, sự cố xóa bảng và kết quả `RESTORE`.
