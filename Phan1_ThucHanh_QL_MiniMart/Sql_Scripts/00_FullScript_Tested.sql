USE master;
GO

IF DB_ID(N'QL_MiniMart') IS NULL
BEGIN
    CREATE DATABASE QL_MiniMart;
END;
GO

ALTER DATABASE QL_MiniMart SET RECOVERY FULL;
GO

USE QL_MiniMart;
GO

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    IF OBJECT_ID(N'dbo.LOAISANPHAM') IS NOT NULL
        OR OBJECT_ID(N'dbo.SANPHAM') IS NOT NULL
        OR OBJECT_ID(N'dbo.KHACHHANG') IS NOT NULL
        OR OBJECT_ID(N'dbo.NHANVIEN') IS NOT NULL
        OR OBJECT_ID(N'dbo.HOADON') IS NOT NULL
        OR OBJECT_ID(N'dbo.CHITIETHOADON') IS NOT NULL
    BEGIN
        THROW 50001, N'Đã có đối tượng trùng tên bảng. Cần kiểm tra cấu trúc trước khi chạy lại.', 1;
    END;

    CREATE TABLE dbo.LOAISANPHAM
    (
        MaLoai INT IDENTITY(1,1) NOT NULL,
        TenLoai NVARCHAR(100) NOT NULL,
        MoTa NVARCHAR(500) NULL,
        CONSTRAINT PK_LOAISANPHAM PRIMARY KEY (MaLoai),
        CONSTRAINT UQ_LOAISANPHAM_TenLoai UNIQUE (TenLoai)
    );

    CREATE TABLE dbo.SANPHAM
    (
        MaSP INT IDENTITY(1,1) NOT NULL,
        TenSP NVARCHAR(150) NOT NULL,
        DonViTinh NVARCHAR(30) NOT NULL,
        GiaBan DECIMAL(18,2) NOT NULL,
        SoLuongTon INT NOT NULL
            CONSTRAINT DF_SANPHAM_SoLuongTon DEFAULT (0),
        MaLoai INT NOT NULL,
        CONSTRAINT PK_SANPHAM PRIMARY KEY (MaSP),
        CONSTRAINT FK_SANPHAM_LOAISANPHAM FOREIGN KEY (MaLoai)
            REFERENCES dbo.LOAISANPHAM (MaLoai),
        CONSTRAINT CK_SANPHAM_GiaBan CHECK (GiaBan > 0),
        CONSTRAINT CK_SANPHAM_SoLuongTon CHECK (SoLuongTon >= 0)
    );

    CREATE TABLE dbo.KHACHHANG
    (
        MaKH INT IDENTITY(1,1) NOT NULL,
        HoTen NVARCHAR(100) NOT NULL,
        SDT VARCHAR(15) NOT NULL,
        DiemTichLuy INT NOT NULL
            CONSTRAINT DF_KHACHHANG_DiemTichLuy DEFAULT (0),
        CONSTRAINT PK_KHACHHANG PRIMARY KEY (MaKH),
        CONSTRAINT UQ_KHACHHANG_SDT UNIQUE (SDT),
        CONSTRAINT CK_KHACHHANG_SDT CHECK (LEN(LTRIM(RTRIM(SDT))) > 0),
        CONSTRAINT CK_KHACHHANG_DiemTichLuy CHECK (DiemTichLuy >= 0)
    );

    CREATE TABLE dbo.NHANVIEN
    (
        MaNV INT IDENTITY(1,1) NOT NULL,
        HoTen NVARCHAR(100) NOT NULL,
        ChucVu NVARCHAR(50) NOT NULL,
        LuongCoBan DECIMAL(18,2) NOT NULL,
        NgayVaoLam DATE NOT NULL,
        CONSTRAINT PK_NHANVIEN PRIMARY KEY (MaNV),
        CONSTRAINT CK_NHANVIEN_LuongCoBan CHECK (LuongCoBan > 0)
    );

    CREATE TABLE dbo.HOADON
    (
        MaHD INT IDENTITY(1,1) NOT NULL,
        NgayLap DATETIME2(0) NOT NULL
            CONSTRAINT DF_HOADON_NgayLap DEFAULT (SYSDATETIME()),
        TongTien DECIMAL(18,2) NOT NULL
            CONSTRAINT DF_HOADON_TongTien DEFAULT (0),
        TrangThai NVARCHAR(30) NOT NULL
            CONSTRAINT DF_HOADON_TrangThai DEFAULT (N'Đã thanh toán'),
        MaKH INT NULL,
        MaNV INT NOT NULL,
        CONSTRAINT PK_HOADON PRIMARY KEY (MaHD),
        CONSTRAINT FK_HOADON_KHACHHANG FOREIGN KEY (MaKH)
            REFERENCES dbo.KHACHHANG (MaKH),
        CONSTRAINT FK_HOADON_NHANVIEN FOREIGN KEY (MaNV)
            REFERENCES dbo.NHANVIEN (MaNV),
        CONSTRAINT CK_HOADON_TongTien CHECK (TongTien >= 0),
        CONSTRAINT CK_HOADON_TrangThai
            CHECK (TrangThai IN (N'Đã thanh toán', N'Đã hủy'))
    );

    CREATE TABLE dbo.CHITIETHOADON
    (
        MaHD INT NOT NULL,
        MaSP INT NOT NULL,
        SoLuong INT NOT NULL,
        DonGiaBan DECIMAL(18,2) NOT NULL,
        CONSTRAINT PK_CHITIETHOADON PRIMARY KEY (MaHD, MaSP),
        CONSTRAINT FK_CHITIETHOADON_HOADON FOREIGN KEY (MaHD)
            REFERENCES dbo.HOADON (MaHD),
        CONSTRAINT FK_CHITIETHOADON_SANPHAM FOREIGN KEY (MaSP)
            REFERENCES dbo.SANPHAM (MaSP),
        CONSTRAINT CK_CHITIETHOADON_SoLuong CHECK (SoLuong > 0),
        CONSTRAINT CK_CHITIETHOADON_DonGiaBan CHECK (DonGiaBan > 0)
    );

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

-- Kiểm tra mô hình phục hồi (RECOVERY FULL)
SELECT name, recovery_model_desc
FROM sys.databases
WHERE name = N'QL_MiniMart';
GO

/* ============================================================================
   PHẦN 2: NẠP DỮ LIỆU MẪU CHO 6 BẢNG (02_InsertData.sql)
   ============================================================================ */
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

/* ============================================================================
   PHẦN 3: 15 CÂU TRUY VẤN NGHIỆP VỤ CSDL QL_MiniMart (03_Queries.sql)
   ============================================================================ */
USE QL_MiniMart;
GO

-- Câu 1: Lọc sản phẩm giá từ 15.000 đến 50.000 còn hàng tồn
SELECT MaSP, TenSP, DonViTinh, GiaBan, SoLuongTon
FROM dbo.SANPHAM
WHERE GiaBan BETWEEN 15000 AND 50000
  AND SoLuongTon > 0
ORDER BY GiaBan ASC, SoLuongTon DESC;
GO

-- Câu 2: Tìm khách hàng họ 'Nguyễn' hoặc họ 'Trần'
SELECT MaKH, HoTen, SDT, DiemTichLuy
FROM dbo.KHACHHANG
WHERE HoTen LIKE N'Nguyễn%'
   OR HoTen LIKE N'Trần%'
ORDER BY DiemTichLuy DESC;
GO

-- Câu 3: Lọc hóa đơn đã thanh toán trong Quý 1 có khách hàng thành viên
SELECT MaHD, NgayLap, TongTien, TrangThai, MaKH, MaNV
FROM dbo.HOADON
WHERE TrangThai = N'Đã thanh toán'
  AND MONTH(NgayLap) IN (1, 2, 3)
  AND MaKH IS NOT NULL
ORDER BY NgayLap DESC;
GO

-- Câu 4: Liệt kê loại sản phẩm và đơn vị tính của hàng tồn dưới 20
SELECT DISTINCT LSP.TenLoai, SP.DonViTinh
FROM dbo.SANPHAM AS SP
INNER JOIN dbo.LOAISANPHAM AS LSP ON SP.MaLoai = LSP.MaLoai
WHERE SP.SoLuongTon < 20
ORDER BY LSP.TenLoai ASC;
GO

-- Câu 5: Xem chi tiết hóa đơn đã thanh toán có thành tiền từ 100.000
SELECT HD.MaHD, HD.NgayLap, KH.HoTen AS TenKhachHang, SP.TenSP,
       CT.SoLuong, CT.DonGiaBan, (CT.SoLuong * CT.DonGiaBan) AS ThanhTien
FROM dbo.HOADON AS HD
INNER JOIN dbo.KHACHHANG AS KH ON HD.MaKH = KH.MaKH
INNER JOIN dbo.CHITIETHOADON AS CT ON HD.MaHD = CT.MaHD
INNER JOIN dbo.SANPHAM AS SP ON CT.MaSP = SP.MaSP
WHERE HD.TrangThai = N'Đã thanh toán'
  AND (CT.SoLuong * CT.DonGiaBan) >= 100000
ORDER BY ThanhTien DESC;
GO

-- Câu 6: Tìm nhân viên chưa từng lập hóa đơn
SELECT NV.MaNV, NV.HoTen
FROM dbo.NHANVIEN AS NV
LEFT JOIN dbo.HOADON AS HD ON NV.MaNV = HD.MaNV
WHERE HD.MaHD IS NULL;
GO

-- Câu 7: Thống kê số mặt hàng, giá thấp nhất, cao nhất, trung bình theo loại
SELECT LSP.MaLoai, LSP.TenLoai,
       COUNT(SP.MaSP) AS SoMatHang,
       MIN(SP.GiaBan) AS GiaThapNhat,
       MAX(SP.GiaBan) AS GiaCaoNhat,
       AVG(SP.GiaBan) AS GiaTrungBinh
FROM dbo.LOAISANPHAM AS LSP
INNER JOIN dbo.SANPHAM AS SP ON LSP.MaLoai = SP.MaLoai
GROUP BY LSP.MaLoai, LSP.TenLoai
ORDER BY GiaTrungBinh DESC;
GO

-- Câu 8: Thống kê nhân viên có từ 2 hóa đơn và tổng doanh thu trên 500.000
SELECT NV.MaNV, NV.HoTen,
       COUNT(HD.MaHD) AS SoHoaDon,
       SUM(HD.TongTien) AS TongDoanhThu
FROM dbo.NHANVIEN AS NV
INNER JOIN dbo.HOADON AS HD ON NV.MaNV = HD.MaNV
WHERE HD.TrangThai = N'Đã thanh toán'
GROUP BY NV.MaNV, NV.HoTen
HAVING COUNT(HD.MaHD) >= 2
   AND SUM(HD.TongTien) > 500000
ORDER BY TongDoanhThu DESC;
GO

-- Câu 9: Top 5 khách hàng có tổng chi tiêu cao nhất
SELECT TOP 5 KH.MaKH, KH.HoTen, KH.SDT,
       SUM(HD.TongTien) AS TongChiTieu
FROM dbo.KHACHHANG AS KH
INNER JOIN dbo.HOADON AS HD ON KH.MaKH = HD.MaKH
WHERE HD.TrangThai = N'Đã thanh toán'
GROUP BY KH.MaKH, KH.HoTen, KH.SDT
ORDER BY TongChiTieu DESC;
GO

-- Câu 10: Thống kê số mặt hàng và tổng giá trị tồn kho theo từng loại sản phẩm
SELECT LSP.MaLoai, LSP.TenLoai,
       COUNT(SP.MaSP) AS SoMatHang,
       ISNULL(SUM(SP.SoLuongTon * SP.GiaBan), 0) AS TongGiaTriTonKho
FROM dbo.LOAISANPHAM AS LSP
LEFT JOIN dbo.SANPHAM AS SP ON LSP.MaLoai = SP.MaLoai
GROUP BY LSP.MaLoai, LSP.TenLoai
ORDER BY TongGiaTriTonKho DESC;
GO

-- Câu 11: Tìm khách hàng có điểm tích lũy cao hơn trung bình
SELECT MaKH, HoTen, SDT, DiemTichLuy
FROM dbo.KHACHHANG
WHERE DiemTichLuy > (
    SELECT AVG(DiemTichLuy)
    FROM dbo.KHACHHANG
)
ORDER BY DiemTichLuy DESC;
GO

-- Câu 12: Tìm sản phẩm có giá bán cao nhất
SELECT MaSP, TenSP, DonViTinh, GiaBan, SoLuongTon
FROM dbo.SANPHAM
WHERE GiaBan >= ALL (
    SELECT GiaBan
    FROM dbo.SANPHAM
);
GO

-- Câu 13: Tìm sản phẩm có giá bán cao hơn giá trung bình của cùng loại
SELECT SP1.MaSP, SP1.TenSP, SP1.MaLoai, SP1.GiaBan
FROM dbo.SANPHAM AS SP1
WHERE SP1.GiaBan > (
    SELECT AVG(SP2.GiaBan)
    FROM dbo.SANPHAM AS SP2
    WHERE SP2.MaLoai = SP1.MaLoai
)
ORDER BY SP1.MaLoai ASC, SP1.GiaBan DESC;
GO

-- Câu 14: Tìm khách hàng chưa có hóa đơn nào đã thanh toán
SELECT KH.MaKH, KH.HoTen, KH.SDT
FROM dbo.KHACHHANG AS KH
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.HOADON AS HD
    WHERE HD.MaKH = KH.MaKH
      AND HD.TrangThai = N'Đã thanh toán'
);
GO

-- Câu 15: Tìm loại sản phẩm có tổng số lượng bán ra nhiều nhất
SELECT LSP.MaLoai, LSP.TenLoai,
       SUM(CT.SoLuong) AS TongSoLuongBan
FROM dbo.LOAISANPHAM AS LSP
INNER JOIN dbo.SANPHAM AS SP ON LSP.MaLoai = SP.MaLoai
INNER JOIN dbo.CHITIETHOADON AS CT ON SP.MaSP = CT.MaSP
INNER JOIN dbo.HOADON AS HD ON CT.MaHD = HD.MaHD
WHERE HD.TrangThai = N'Đã thanh toán'
GROUP BY LSP.MaLoai, LSP.TenLoai
HAVING SUM(CT.SoLuong) >= ALL (
    SELECT SUM(CT2.SoLuong)
    FROM dbo.SANPHAM AS SP2
    INNER JOIN dbo.CHITIETHOADON AS CT2 ON SP2.MaSP = CT2.MaSP
    INNER JOIN dbo.HOADON AS HD2 ON CT2.MaHD = HD2.MaHD
    WHERE HD2.TrangThai = N'Đã thanh toán'
    GROUP BY SP2.MaLoai
);
GO