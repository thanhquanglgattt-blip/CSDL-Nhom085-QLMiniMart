-- Phần 1 - Lê Đăng Khoa - Quản lý bán hàng siêu thị mini.
-- Chạy bằng SSMS trên SQL Server. Tài khoản cần quyền tạo database và bảng.
-- Các mã đơn dùng INT IDENTITY(1,1). MaKH được NULL cho khách vãng lai.
-- Nếu database đã có một trong sáu bảng, dừng tạo bảng để tránh trộn cấu trúc.
-- Sau khi nạp dữ liệu, cần FULL BACKUP đầu tiên trước khi BACKUP LOG ở Phần 2.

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

-- TongTien phải được cập nhật bằng SUM(SoLuong * DonGiaBan) của từng hóa đơn.
-- Việc thêm/sửa/xóa chi tiết, cập nhật tổng tiền và tồn kho cần cùng giao tác.
-- DonGiaBan là giá tại thời điểm bán, có thể khác GiaBan hiện tại của sản phẩm.
-- Bảng và ràng buộc đã được tạo. Truy vấn dưới đây kiểm tra recovery model.
SELECT name, recovery_model_desc
FROM sys.databases
WHERE name = N'QL_MiniMart';
GO
