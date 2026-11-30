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