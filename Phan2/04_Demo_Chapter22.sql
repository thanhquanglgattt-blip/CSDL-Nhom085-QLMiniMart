-- Lê Đăng Khoa - Thực hành Chương 22.
-- Ba kịch bản: WAL/UNDO, CHECKPOINT và sao lưu/phục hồi.
-- Chạy 01_CreateTables.sql trước. Sử dụng SQL Server 2016 trở lên.
-- Demo sử dụng bản sao QL_MiniMart_DemoKhoa.
-- Có thể đặt @ThuMucBackup thành thư mục SQL Server được quyền đọc/ghi.

USE master;
GO
SET NOCOUNT ON;
SET IMPLICIT_TRANSACTIONS OFF;
SET XACT_ABORT ON;

IF OBJECT_ID('tempdb..#DemoKhoa') IS NOT NULL
    DROP TABLE #DemoKhoa;

CREATE TABLE #DemoKhoa
(
    ThuMuc NVARCHAR(4000) NOT NULL,
    FullPath NVARCHAR(4000) NOT NULL,
    LogPath NVARCHAR(4000) NOT NULL,
    SanSang BIT NOT NULL DEFAULT (0),
    CoThePhucHoi BIT NOT NULL DEFAULT (0),
    SDTMoi VARCHAR(15) NULL,
    MaSP INT NULL,
    GiaCu DECIMAL(18,2) NULL,
    TonCu INT NULL
);

DECLARE @ThuMucBackup NVARCHAR(4000) = NULL; -- Ví dụ N'D:\SQLBackup\'
DECLARE @DataPath NVARCHAR(4000);
DECLARE @LogPath NVARCHAR(4000);
DECLARE @Token VARCHAR(32) = REPLACE(CONVERT(VARCHAR(36), NEWID()), '-', '');
DECLARE @NguonBackup NVARCHAR(4000);
DECLARE @Sql NVARCHAR(MAX);

IF DB_ID(N'QL_MiniMart') IS NULL
    THROW 50001, N'Chạy 01_CreateTables.sql để tạo QL_MiniMart trước.', 1;

SET @DataPath = CONVERT(NVARCHAR(4000), SERVERPROPERTY('InstanceDefaultDataPath'));
SET @LogPath = CONVERT(NVARCHAR(4000), SERVERPROPERTY('InstanceDefaultLogPath'));

IF @DataPath IS NULL
BEGIN
    SELECT @DataPath = LEFT(physical_name,
        LEN(physical_name) - CHARINDEX(N'\', REVERSE(physical_name)) + 1)
    FROM sys.master_files
    WHERE database_id = DB_ID(N'QL_MiniMart') AND file_id = 1;
END;
SET @LogPath = COALESCE(@LogPath, @DataPath);
SET @ThuMucBackup = COALESCE(@ThuMucBackup,
    CONVERT(NVARCHAR(4000), SERVERPROPERTY('InstanceDefaultBackupPath')), @DataPath);

IF RIGHT(@ThuMucBackup, 1) NOT IN (N'\', N'/')
    SET @ThuMucBackup += N'\';
IF RIGHT(@DataPath, 1) NOT IN (N'\', N'/')
    SET @DataPath += N'\';
IF RIGHT(@LogPath, 1) NOT IN (N'\', N'/')
    SET @LogPath += N'\';

INSERT INTO #DemoKhoa (ThuMuc, FullPath, LogPath)
VALUES (@ThuMucBackup, @ThuMucBackup + N'Khoa_Full_' + @Token + N'.bak',
        @ThuMucBackup + N'Khoa_Log_' + @Token + N'.trn');

IF DB_ID(N'QL_MiniMart_DemoKhoa') IS NULL
BEGIN
    SET @NguonBackup = @ThuMucBackup + N'Khoa_Nguon_' + @Token + N'.bak';
    BACKUP DATABASE QL_MiniMart TO DISK = @NguonBackup
        WITH COPY_ONLY, INIT, CHECKSUM;

    -- Lấy tên logic từ CSDL nguồn để không phụ thuộc tên file của máy khác.
    SET @Sql = N'RESTORE DATABASE QL_MiniMart_DemoKhoa FROM DISK = N'''
        + REPLACE(@NguonBackup, '''', '''''') + N''' WITH RECOVERY, CHECKSUM';
    DECLARE @LogicalName SYSNAME, @FileId INT, @FileType INT;
    DECLARE @NewFile NVARCHAR(4000);
    DECLARE TepNguon CURSOR LOCAL FAST_FORWARD FOR
        SELECT name, file_id, type FROM sys.master_files
        WHERE database_id = DB_ID(N'QL_MiniMart') ORDER BY file_id;
    OPEN TepNguon;
    FETCH NEXT FROM TepNguon INTO @LogicalName, @FileId, @FileType;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        IF @FileType NOT IN (0, 1)
            THROW 50002, N'Demo hỗ trợ file dữ liệu và log thông thường.', 1;
        SET @NewFile = CASE WHEN @FileType = 1 THEN @LogPath ELSE @DataPath END
            + N'QL_MiniMart_DemoKhoa_' + CONVERT(NVARCHAR(10), @FileId)
            + CASE WHEN @FileType = 1 THEN N'.ldf' ELSE N'.mdf' END;
        SET @Sql += N', MOVE N''' + REPLACE(@LogicalName, '''', '''''')
            + N''' TO N''' + REPLACE(@NewFile, '''', '''''') + N'''';
        FETCH NEXT FROM TepNguon INTO @LogicalName, @FileId, @FileType;
    END;
    CLOSE TepNguon;
    DEALLOCATE TepNguon;
    EXEC sys.sp_executesql @Sql;
END;

IF (SELECT state_desc FROM sys.databases WHERE name = N'QL_MiniMart_DemoKhoa') <> N'ONLINE'
    THROW 50003, N'Bản demo chưa ONLINE. Kiểm tra lỗi RESTORE của lần chạy trước.', 1;

ALTER DATABASE QL_MiniMart_DemoKhoa SET RECOVERY FULL;
ALTER DATABASE QL_MiniMart_DemoKhoa SET DELAYED_DURABILITY = DISABLED;
UPDATE #DemoKhoa SET SanSang = 1;
SELECT N'00_CHUAN_BI' AS Moc, name, state_desc, recovery_model_desc
FROM sys.databases WHERE name IN (N'QL_MiniMart', N'QL_MiniMart_DemoKhoa');
GO

USE QL_MiniMart_DemoKhoa;
GO
SET NOCOUNT ON;
SET IMPLICIT_TRANSACTIONS OFF;
SET XACT_ABORT ON;
IF OBJECT_ID('tempdb..#DemoKhoa') IS NULL
    THROW 50004, N'Chạy từ đầu file trong cùng một cửa sổ truy vấn.', 1;
IF NOT EXISTS (SELECT 1 FROM #DemoKhoa WHERE SanSang = 1)
    THROW 50005, N'Khâu chuẩn bị thất bại. Sửa lỗi trước khi tiếp tục.', 1;

-- Tạo bộ dữ liệu nhỏ phục vụ demo trên bản sao.
DECLARE @MaLoai INT, @MaSP INT, @MaNV INT, @MaHD INT;
BEGIN TRY
    BEGIN TRANSACTION;
    SELECT @MaLoai = MaLoai FROM dbo.LOAISANPHAM WHERE TenLoai = N'Loại demo Khoa';
    IF @MaLoai IS NULL
    BEGIN
        INSERT dbo.LOAISANPHAM (TenLoai, MoTa)
        VALUES (N'Loại demo Khoa', N'Dữ liệu phục vụ demo Chương 22');
        SET @MaLoai = CONVERT(INT, SCOPE_IDENTITY());
    END;
    INSERT dbo.SANPHAM (TenSP, DonViTinh, GiaBan, SoLuongTon, MaLoai)
    VALUES (N'Sản phẩm demo Khoa', N'Hộp', 20000, 100, @MaLoai);
    SET @MaSP = CONVERT(INT, SCOPE_IDENTITY());
    INSERT dbo.NHANVIEN (HoTen, ChucVu, LuongCoBan, NgayVaoLam)
    VALUES (N'Nhân viên demo Khoa', N'Thu ngân', 6000000, CONVERT(DATE, GETDATE()));
    SET @MaNV = CONVERT(INT, SCOPE_IDENTITY());
    INSERT dbo.HOADON (TongTien, TrangThai, MaKH, MaNV)
    VALUES (40000, N'Đã thanh toán', NULL, @MaNV);
    SET @MaHD = CONVERT(INT, SCOPE_IDENTITY());
    INSERT dbo.CHITIETHOADON (MaHD, MaSP, SoLuong, DonGiaBan)
    VALUES (@MaHD, @MaSP, 2, 20000);
    COMMIT TRANSACTION;

    UPDATE c SET MaSP = @MaSP, GiaCu = s.GiaBan, TonCu = s.SoLuongTon
    FROM #DemoKhoa AS c JOIN dbo.SANPHAM AS s ON s.MaSP = @MaSP;

    -- KỊCH BẢN 1 - WAL, LSN và UNDO.
    SELECT N'01_TRUOC_CAP_NHAT' AS Moc, MaSP, TenSP, GiaBan, SoLuongTon
    FROM dbo.SANPHAM WHERE MaSP = @MaSP;

    BEGIN TRANSACTION KHOA_WAL WITH MARK N'Demo WAL va UNDO';
    UPDATE dbo.SANPHAM SET GiaBan = GiaBan + 1000 WHERE MaSP = @MaSP;
    SELECT N'02_DANG_GIAO_TAC' AS Moc, MaSP, GiaBan, SoLuongTon
    FROM dbo.SANPHAM WHERE MaSP = @MaSP;

    -- Ép log hiện tại xuống đĩa trước khi đọc minh họa.
    EXEC sys.sp_flush_log;
    DECLARE @TranId NVARCHAR(50);
    SELECT TOP (1) @TranId = [Transaction ID]
    FROM sys.fn_dblog(NULL, NULL)
    WHERE [Operation] = N'LOP_BEGIN_XACT' AND [Transaction Name] = N'KHOA_WAL'
    ORDER BY [Current LSN] DESC;
    IF @TranId IS NULL
        THROW 50006, N'Không tìm thấy giao tác KHOA_WAL trong fn_dblog.', 1;

    SELECT N'03_LOG_WAL' AS Moc, [Current LSN], [Operation], [Context],
           [Transaction ID], [AllocUnitName]
    FROM sys.fn_dblog(NULL, NULL)
    WHERE [Transaction ID] = @TranId
    ORDER BY [Current LSN];

    ROLLBACK TRANSACTION KHOA_WAL;
    SELECT N'04_SAU_ROLLBACK' AS Moc, s.MaSP, s.GiaBan, c.GiaCu,
           s.SoLuongTon, CASE WHEN s.GiaBan = c.GiaCu AND s.SoLuongTon = c.TonCu
                             THEN N'ĐẠT' ELSE N'KHÔNG ĐẠT' END AS KiemTra
    FROM dbo.SANPHAM AS s JOIN #DemoKhoa AS c ON s.MaSP = c.MaSP;
    IF EXISTS (SELECT 1 FROM dbo.SANPHAM AS s JOIN #DemoKhoa AS c ON s.MaSP = c.MaSP
               WHERE s.GiaBan <> c.GiaCu OR s.SoLuongTon <> c.TonCu)
        THROW 50007, N'Giá hoặc tồn kho sau ROLLBACK chưa khớp.', 1;

    -- KỊCH BẢN 2 - CHECKPOINT.
    DECLARE @LSNTruoc NVARCHAR(50);
    SELECT @LSNTruoc = MAX([Current LSN]) FROM sys.fn_dblog(NULL, NULL);
    CHECKPOINT;
    SELECT N'05_CHECKPOINT' AS Moc, [Current LSN], [Operation], [Context],
           [Transaction ID]
    FROM sys.fn_dblog(NULL, NULL)
    WHERE [Operation] IN (N'LOP_BEGIN_CKPT', N'LOP_END_CKPT')
      AND (@LSNTruoc IS NULL OR [Current LSN] > @LSNTruoc)
    ORDER BY [Current LSN];

    IF NOT EXISTS (SELECT 1 FROM sys.fn_dblog(NULL, NULL)
        WHERE [Operation] = N'LOP_END_CKPT'
          AND (@LSNTruoc IS NULL OR [Current LSN] > @LSNTruoc))
        THROW 50008, N'Chưa đọc được log CHECKPOINT mới.', 1;

    -- KỊCH BẢN 3 - FULL BACKUP, LOG BACKUP và phục hồi.
    DECLARE @Full NVARCHAR(4000), @Log NVARCHAR(4000), @SDT VARCHAR(15);
    SELECT @Full = FullPath, @Log = LogPath FROM #DemoKhoa;
    IF OBJECT_ID('tempdb..#ChiTietTruoc') IS NOT NULL DROP TABLE #ChiTietTruoc;
    SELECT MaHD, MaSP, SoLuong, DonGiaBan INTO #ChiTietTruoc FROM dbo.CHITIETHOADON;
    BACKUP DATABASE QL_MiniMart_DemoKhoa TO DISK = @Full WITH INIT, CHECKSUM;
    RESTORE VERIFYONLY FROM DISK = @Full WITH CHECKSUM;

    -- Tạo SDT chưa trùng để lần chạy sau vẫn dùng được.
    SET @SDT = '0900000000';
    WHILE EXISTS (SELECT 1 FROM dbo.KHACHHANG WHERE SDT = @SDT)
        SET @SDT = RIGHT('0000000000' + CONVERT(VARCHAR(15), CONVERT(BIGINT, @SDT) + 1), 10);
    INSERT dbo.KHACHHANG (HoTen, SDT, DiemTichLuy)
    VALUES (N'Khách demo phục hồi Khoa', @SDT, 10);
    UPDATE #DemoKhoa SET SDTMoi = @SDT;
    SELECT N'06_KHACH_SAU_FULL_BACKUP' AS Moc, MaKH, HoTen, SDT, DiemTichLuy
    FROM dbo.KHACHHANG WHERE SDT = @SDT;

    BACKUP LOG QL_MiniMart_DemoKhoa TO DISK = @Log WITH INIT, CHECKSUM;
    RESTORE VERIFYONLY FROM DISK = @Log WITH CHECKSUM;

    SELECT N'07_THONG_TIN_BACKUP' AS Moc, b.type, b.first_lsn, b.last_lsn,
           b.database_backup_lsn, m.physical_device_name
    FROM msdb.dbo.backupset AS b
    JOIN msdb.dbo.backupmediafamily AS m ON b.media_set_id = m.media_set_id
    WHERE b.database_name = N'QL_MiniMart_DemoKhoa'
      AND m.physical_device_name IN (@Full, @Log)
    ORDER BY b.backup_set_id;

    -- Lỗi được tạo SAU bản log backup để phục hồi tới thời điểm trước lỗi.
    DROP TABLE dbo.CHITIETHOADON;
    SELECT N'08_SAU_XOA_BANG' AS Moc,
           OBJECT_ID(N'dbo.CHITIETHOADON', N'U') AS ObjectIdChiTiet;
    UPDATE #DemoKhoa SET CoThePhucHoi = 1;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

USE master;
GO
-- #DemoKhoa và #ChiTietTruoc còn tồn tại trong cùng phiên SSMS.
IF OBJECT_ID('tempdb..#DemoKhoa') IS NULL
    THROW 50009, N'Cần chạy demo trong cùng một cửa sổ truy vấn.', 1;
IF NOT EXISTS (SELECT 1 FROM #DemoKhoa WHERE CoThePhucHoi = 1)
    THROW 50010, N'Demo chưa hoàn tất sao lưu. Kiểm tra lỗi ở khối phía trên.', 1;

DECLARE @Full NVARCHAR(4000), @Log NVARCHAR(4000);
SELECT @Full = FullPath, @Log = LogPath FROM #DemoKhoa;
BEGIN TRY
    ALTER DATABASE QL_MiniMart_DemoKhoa SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    -- REPLACE dùng để quay lại trước lỗi đã chủ động tạo trên bản sao demo.
    RESTORE DATABASE QL_MiniMart_DemoKhoa FROM DISK = @Full
        WITH REPLACE, NORECOVERY, CHECKSUM;
    RESTORE LOG QL_MiniMart_DemoKhoa FROM DISK = @Log
        WITH RECOVERY, CHECKSUM;
    ALTER DATABASE QL_MiniMart_DemoKhoa SET MULTI_USER;

    SELECT N'09_SAU_PHUC_HOI' AS Moc, name, state_desc, recovery_model_desc
    FROM sys.databases WHERE name = N'QL_MiniMart_DemoKhoa';
    -- Biên dịch truy vấn kiểm tra sau khi RESTORE đã tạo lại bảng.
    EXEC sys.sp_executesql N'    SELECT N''10_KIEM_TRA_BANG'' AS Moc,
           OBJECT_ID(N''QL_MiniMart_DemoKhoa.dbo.CHITIETHOADON'', N''U'') AS ObjectIdChiTiet,
           (SELECT COUNT(*) FROM QL_MiniMart_DemoKhoa.dbo.CHITIETHOADON) AS SoDong;

    IF EXISTS (SELECT MaHD, MaSP, SoLuong, DonGiaBan FROM #ChiTietTruoc
               EXCEPT SELECT MaHD, MaSP, SoLuong, DonGiaBan
               FROM QL_MiniMart_DemoKhoa.dbo.CHITIETHOADON)
       OR EXISTS (SELECT MaHD, MaSP, SoLuong, DonGiaBan
                  FROM QL_MiniMart_DemoKhoa.dbo.CHITIETHOADON
                  EXCEPT SELECT MaHD, MaSP, SoLuong, DonGiaBan FROM #ChiTietTruoc)
        THROW 50011, N''Chi tiết hóa đơn phục hồi chưa khớp dữ liệu trước lỗi.'', 1;

    SELECT N''11_KIEM_TRA_KHACH_MOI'' AS Moc, k.MaKH, k.HoTen, k.SDT, k.DiemTichLuy
    FROM QL_MiniMart_DemoKhoa.dbo.KHACHHANG AS k
    JOIN #DemoKhoa AS c ON k.SDT = c.SDTMoi;
    IF NOT EXISTS (SELECT 1 FROM QL_MiniMart_DemoKhoa.dbo.KHACHHANG AS k
                   JOIN #DemoKhoa AS c ON k.SDT = c.SDTMoi)
        THROW 50012, N''Chưa phục hồi được khách hàng thêm sau FULL BACKUP.'', 1;

';

    SELECT N'12_KET_LUAN' AS Moc,
           N'ĐẠT: rollback đúng; có log checkpoint; chi tiết và khách mới đã phục hồi.'
           AS KetQua, FullPath, LogPath
    FROM #DemoKhoa;
END TRY
BEGIN CATCH
    IF EXISTS (SELECT 1 FROM sys.databases
               WHERE name = N'QL_MiniMart_DemoKhoa' AND state_desc = N'ONLINE')
        ALTER DATABASE QL_MiniMart_DemoKhoa SET MULTI_USER;
    THROW;
END CATCH;
GO
