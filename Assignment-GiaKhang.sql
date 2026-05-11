CREATE DATABASE GiaKhang
USE GiaKhang
DROP TABLE PhieuMuon
DROP TABLE DocGia
DROP TABLE Sach
CREATE TABLE DocGia (
	MaDG VARCHAR(20) PRIMARY KEY,
	HoTen NVARCHAR(30) NOT NULL,
	Email VARCHAR(30) UNIQUE NOT NULL,
	Tuoi INT CHECK(Tuoi > 10 AND Tuoi < 80)
);

CREATE TABLE Sach (
	MaSach VARCHAR(20) PRIMARY KEY,
	TenSach NVARCHAR(30) NOT NULL,
	TheLoai NVARCHAR (20) NOT NULL,
	SoLuongTon INT DEFAULT 0 CHECK (SoLuongTon >= 0)
);

CREATE TABLE PhieuMuon (
	MaPhieu INT PRIMARY KEY IDENTITY(1,1),
	MaDG VARCHAR(20),
	MaSach VARCHAR(20),
	NgayMuon DATETIME DEFAULT GETDATE(),
	CONSTRAINT FK_MaDG FOREIGN KEY (MaDG) REFERENCES DocGia(MaDG),
	CONSTRAINT FK_MaSach FOREIGN KEY (MaSach) REFERENCES Sach(MaSach)
);

INSERT INTO DocGia (MaDG, HoTen, Email, Tuoi) VALUES 
(1, N'Bùi Đức Trí', 'tri@gmail.com', 23),
(2, N'Hoàng Nguyễn Gia Khang', 'khang.hng@gmail.com', 16),
(3, N'Trịnh Tuấn Anh', 'tuananh@gmail.com', 20);

INSERT INTO Sach (MaSach, TenSach, TheLoai, SoLuongTon) VALUES 
(101, N'React', N'Tin học', 15),
(102, N'Pascal', N'Toán học', 10),
(103, N'Destination B2', N'Tiếng Anh', 5),
(104, N'Lịch sử văn học thế giới', N'Văn học', 8),
(105, N'Thuyết tương đối', N'Vật lý', 12);

INSERT INTO PhieuMuon (MaDG, MaSach) VALUES 
(1, 101),
(2, 103), 
(3, 105);

CREATE VIEW vw_DanhSachMuonSach AS
SELECT 
    pm.MaPhieu, 
    dg.HoTen AS TenDocGia, 
    s.TenSach, 
    pm.NgayMuon
FROM PhieuMuon pm
JOIN DocGia dg ON pm.MaDG = dg.MaDG
JOIN Sach s ON pm.MaSach = s.MaSach;


SELECT * FROM Sach
WHERE TheLoai = N'Tin học' 
  AND SoLuongTon > 0;

 SELECT DISTINCT
    dg.HoTen, 
    s.TenSach
FROM DocGia dg
JOIN PhieuMuon pm ON dg.MaDG = pm.MaDG
JOIN Sach s ON pm.MaSach = s.MaSach;

CREATE TRIGGER trg_GiamTonKho_KhiMuon
ON PhieuMuon
AFTER INSERT
AS
BEGIN
    UPDATE Sach
    SET SoLuongTon = SoLuongTon - 1
    FROM Sach
    INNER JOIN inserted ON Sach.MaSach = inserted.MaSach;
END;


SELECT MaSach, TenSach, SoLuongTon FROM Sach WHERE MaSach = '101';
INSERT INTO PhieuMuon (MaDG, MaSach) VALUES ('1', '101');
SELECT MaSach, TenSach, SoLuongTon FROM Sach WHERE MaSach = '101';

CREATE PROCEDURE sp_DemSoLanMuonSach
    @MaDG VARCHAR(20),
    @TongSoLan INT OUTPUT
AS
BEGIN
    SELECT @TongSoLan = COUNT(*) 
    FROM PhieuMuon 
    WHERE MaDG = @MaDG;
END;

DECLARE @Count INT;
EXEC sp_DemSoLanMuonSach 
    @MaDG = '1', 
    @TongSoLan = @Count OUTPUT;
PRINT N'Tổng số lần mượn sách của độc giả 1 là: ' + CAST(@Count AS NVARCHAR(10));