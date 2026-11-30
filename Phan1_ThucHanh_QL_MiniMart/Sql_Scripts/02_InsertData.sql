-- Phần 2 - Trương Đức Nguyên - Thêm dữ liệu mẫu QL_MiniMart

USE QL_MiniMart;
GO

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    -- Chặn chạy trùng dữ liệu
    IF EXISTS (SELECT 1 FROM dbo.LOAISANPHAM)
        OR EXISTS (SELECT 1 FROM dbo.SANPHAM)
        OR EXISTS (SELECT 1 FROM dbo.KHACHHANG)
        OR EXISTS (SELECT 1 FROM dbo.NHANVIEN)
        OR EXISTS (SELECT 1 FROM dbo.HOADON)
        OR EXISTS (SELECT 1 FROM dbo.CHITIETHOADON)
    BEGIN
        THROW 50002, N'Dữ liệu đã tồn tại trong bảng. Hãy làm sạch bảng hoặc tạo lại DB trước khi chạy lại script này.', 1;
    END;

    -- 1. LOAISANPHAM (10 dòng)
    INSERT INTO dbo.LOAISANPHAM (TenLoai, MoTa)
    VALUES
        (N'Nước giải khát', N'Nước ngọt có gas, nước suối, trà đóng chai'),
        (N'Sữa và chế phẩm sữa', N'Sữa tươi, sữa chua, phô mai, sữa đặc'),
        (N'Bánh kẹo', N'Bánh quy, snack, sô cô la và kẹo các loại'),
        (N'Mì và thực phẩm ăn liền', N'Mì gói, phở ăn liền, cháo gói, bún khô'),
        (N'Gia vị nhà bếp', N'Nước mắm, dầu ăn, hạt nêm, nước tương'),
        (N'Hóa mỹ phẩm', N'Dầu gội, sữa tắm, nước giặt, nước xả vải'),
        (N'Đồ gia dụng', N'Bình giữ nhiệt, hộp đựng thực phẩm, dụng cụ bếp'),
        (N'Thực phẩm đông lạnh', N'Xúc xích, cá viên, há cảo, thịt đông lạnh'),
        (N'Rau củ và trái cây', N'Trái cây nhập khẩu và rau củ tươi đóng gói'),
        (N'Văn phòng phẩm', N'Bút viết, sổ tay, tập vở và dụng cụ học tập');

    -- 2. SANPHAM (15 dòng; MaSP 14, 15 chưa bán)
    INSERT INTO dbo.SANPHAM (TenSP, DonViTinh, GiaBan, SoLuongTon, MaLoai)
    VALUES
        (N'Nước ngọt Coca-Cola 330ml',          N'Lon',   10000.00, 120, 1),
        (N'Nước tinh khiết Aquafina 500ml',     N'Chai',   6000.00, 150, 1),
        (N'Sữa tươi Vinamilk 100% 1L',          N'Hộp',   38000.00,  75, 2),
        (N'Sữa chua TH True Yogurt lốc 4 hộp',  N'Lốc',   32000.00,  60, 2),
        (N'Bánh quy Oreo Vani 133g',            N'Hộp',   28000.00,  85, 3),
        (N'Mì Hảo Hảo Tôm Chua Cay thùng 30',   N'Thùng', 118000.00, 50, 4),
        (N'Phở ăn liền Cung Đình bò 68g',       N'Gói',   12000.00,  90, 4),
        (N'Nước mắm Nam Ngư 750ml',             N'Chai',  48000.00,  40, 5),
        (N'Dầu ăn đậu nành Simply 2L',          N'Can',  125000.00,  35, 5),
        (N'Dầu gội Clear Bạc Hà 630g',          N'Chai', 185000.00,  30, 6),
        (N'Nước giặt OMO Matic 3.6kg',          N'Túi',  215000.00,  25, 6),
        (N'Bình giữ nhiệt Lock&Lock 500ml',     N'Cái',  320000.00,  15, 7),
        (N'Xúc xích tiệt trùng Đức Việt 500g',  N'Gói',   85000.00,  40, 8),
        (N'Táo Fuji nhập khẩu túi 1kg',         N'Túi',   79000.00,  35, 9),
        (N'Sổ tay bìa cứng A5 200 trang',       N'Quyển', 45000.00,  65, 10);

    -- 3. KHACHHANG (12 dòng)
    INSERT INTO dbo.KHACHHANG (HoTen, SDT, DiemTichLuy)
    VALUES
        (N'Nguyễn Minh Anh',    '0901234501', 1250),
        (N'Trần Quốc Bảo',      '0901234502',  820),
        (N'Lê Thị Thu Hà',      '0901234503',  640),
        (N'Phạm Hoàng Nam',     '0901234504',  150),
        (N'Võ Thị Kim Ngân',    '0901234505',  980),
        (N'Đặng Gia Huy',       '0901234506',  310),
        (N'Bùi Thanh Thảo',     '0901234507',  540),
        (N'Hoàng Đức Mạnh',     '0901234508',   80),
        (N'Ngô Ngọc Linh',      '0901234509',  720),
        (N'Dương Tuấn Kiệt',    '0901234510',    0),
        (N'Phan Thị Mỹ Duyên',  '0901234511',  430),
        (N'Lý Thành Đạt',       '0901234512',  210);

    -- 4. NHANVIEN (10 dòng)
    INSERT INTO dbo.NHANVIEN (HoTen, ChucVu, LuongCoBan, NgayVaoLam)
    VALUES
        (N'Nguyễn Văn Hùng',    N'Quản lý cửa hàng', 15000000.00, '2022-03-01'),
        (N'Trần Thị Mai',       N'Thu ngân',          7500000.00, '2023-06-15'),
        (N'Lê Hoàng Phúc',      N'Thu ngân',          7500000.00, '2023-09-10'),
        (N'Phạm Ngọc Trâm',     N'Thu ngân',          7200000.00, '2024-01-20'),
        (N'Vũ Minh Quân',       N'Nhân viên bán hàng',6800000.00, '2024-04-05'),
        (N'Đỗ Thị Lan Anh',     N'Nhân viên bán hàng',6800000.00, '2024-07-12'),
        (N'Bùi Quang Vinh',     N'Nhân viên kho',     7000000.00, '2023-11-01'),
        (N'Hoàng Thị Yến',      N'Kiểm kê hàng hóa',  8000000.00, '2023-02-18'),
        (N'Ngô Văn Sơn',        N'Nhân viên kho',     7000000.00, '2025-01-08'),
        (N'Trịnh Thảo Vy',      N'Thu ngân',          7200000.00, '2025-05-02');

    -- 5. HOADON (12 dòng; MaKH NULL là khách vãng lai)
    INSERT INTO dbo.HOADON (NgayLap, TrangThai, MaKH, MaNV)
    VALUES
        ('2026-01-10 08:45:00', N'Đã thanh toán', 1,    2),
        ('2026-01-18 14:20:00', N'Đã thanh toán', 2,    3),
        ('2026-01-25 19:10:00', N'Đã thanh toán', 3,    2),
        ('2026-02-05 09:30:00', N'Đã thanh toán', 4,    4),
        ('2026-02-14 16:05:00', N'Đã hủy',        5,    3),
        ('2026-02-22 11:15:00', N'Đã thanh toán', NULL, 5),
        ('2026-03-04 10:00:00', N'Đã thanh toán', 1,    4),
        ('2026-03-15 17:40:00', N'Đã thanh toán', 6,    2),
        ('2026-03-27 18:25:00', N'Đã thanh toán', 7,    6),
        ('2026-04-03 13:50:00', N'Đã hủy',        8,    5),
        ('2026-04-12 08:15:00', N'Đã thanh toán', NULL, 10),
        ('2026-04-20 20:05:00', N'Đã thanh toán', 1,    1);

    -- 6. CHITIETHOADON (25 dòng)
    INSERT INTO dbo.CHITIETHOADON (MaHD, MaSP, SoLuong, DonGiaBan)
    VALUES
        (1,  1, 6,  10000.00),
        (1,  3, 2,  38000.00),
        (1,  5, 2,  28000.00),
        (2,  2, 10,  6000.00),
        (2,  6, 1, 115000.00),
        (3,  4, 3,  32000.00),
        (3,  8, 1,  48000.00),
        (3, 10, 1, 185000.00),
        (4,  1, 12, 10000.00),
        (4,  7, 5,  12000.00),
        (5, 11, 1, 215000.00),
        (5, 12, 1, 320000.00),
        (6,  2, 4,   6000.00),
        (6,  5, 3,  28000.00),
        (7,  3, 4,  38000.00),
        (7,  9, 1, 125000.00),
        (7, 13, 2,  85000.00),
        (8,  1, 8,  10000.00),
        (8,  6, 2, 118000.00),
        (9,  4, 2,  32000.00),
        (9, 10, 2, 180000.00),
        (10, 7, 10, 12000.00),
        (11, 2, 6,   6000.00),
        (11, 8, 2,  48000.00),
        (12, 11, 2, 215000.00);

    -- 7. Cập nhật TongTien cho HOADON
    UPDATE hd
    SET hd.TongTien = ct.TongThanhTien
    FROM dbo.HOADON AS hd
    INNER JOIN (
        SELECT MaHD, SUM(SoLuong * DonGiaBan) AS TongThanhTien
        FROM dbo.CHITIETHOADON
        GROUP BY MaHD
    ) AS ct ON hd.MaHD = ct.MaHD;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

-- Kiểm tra số dòng các bảng
SELECT N'LOAISANPHAM'   AS TenBang, COUNT(*) AS SoDong FROM dbo.LOAISANPHAM
UNION ALL
SELECT N'SANPHAM',                  COUNT(*) FROM dbo.SANPHAM
UNION ALL
SELECT N'KHACHHANG',                COUNT(*) FROM dbo.KHACHHANG
UNION ALL
SELECT N'NHANVIEN',                 COUNT(*) FROM dbo.NHANVIEN
UNION ALL
SELECT N'HOADON',                   COUNT(*) FROM dbo.HOADON
UNION ALL
SELECT N'CHITIETHOADON',            COUNT(*) FROM dbo.CHITIETHOADON;
GO