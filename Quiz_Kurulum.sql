/* =====================================================================
   VERİTABANI YÖNETİM SİSTEMLERİ - DÖNEM SONU QUIZ
   SENARYO: ONLINE KURS MERKEZİ (KursMerkeziDB)
   KURULUM BETİĞİ: Tabloları oluşturur ve örnek verileri ekler.

   Bu betiği SSMS'te baştan sona çalıştırın (F5). Betik tekrar
   çalıştırılabilir: veritabanı varsa önce silinip yeniden oluşturulur.
   ===================================================================== */
USE master;
GO

IF DB_ID(N'KursMerkeziDB') IS NOT NULL
BEGIN
    ALTER DATABASE KursMerkeziDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE KursMerkeziDB;
END
GO

CREATE DATABASE KursMerkeziDB;
GO
USE KursMerkeziDB;
GO

/* ---------------------------------------------------------------------
   TABLOLAR
   --------------------------------------------------------------------- */

-- Kurs kategorileri
CREATE TABLE Kategoriler (
    KategoriID   INT IDENTITY(1,1) PRIMARY KEY,
    KategoriAdi  NVARCHAR(50) NOT NULL UNIQUE
);

-- Eğitmenler. MentorID, eğitmenin mentoru olan başka bir eğitmeni gösterir.
CREATE TABLE Egitmenler (
    EgitmenID  INT IDENTITY(1,1) PRIMARY KEY,
    Ad         NVARCHAR(50) NOT NULL,
    Soyad      NVARCHAR(50) NOT NULL,
    Brans      NVARCHAR(50) NOT NULL,
    Maas       DECIMAL(10,2) NOT NULL CHECK (Maas > 0),
    MentorID   INT NULL,
    CONSTRAINT FK_Egitmenler_Mentor FOREIGN KEY (MentorID) REFERENCES Egitmenler(EgitmenID)
);

-- Öğrenciler
CREATE TABLE Ogrenciler (
    OgrenciID    INT IDENTITY(1,1) PRIMARY KEY,
    Ad           NVARCHAR(50)  NOT NULL,
    Soyad        NVARCHAR(50)  NOT NULL,
    Sehir        NVARCHAR(50)  NOT NULL,
    Eposta       NVARCHAR(100) NULL UNIQUE,
    KayitTarihi  DATE NOT NULL DEFAULT GETDATE()
);
GO

-- Kurslar (her kursun bir kategorisi ve bir eğitmeni vardır)
CREATE TABLE Kurslar (
    KursID           INT IDENTITY(1,1) PRIMARY KEY,
    KursAdi          NVARCHAR(100) NOT NULL,
    KategoriID       INT NOT NULL,
    EgitmenID        INT NOT NULL,
    Ucret            DECIMAL(10,2) NOT NULL CHECK (Ucret > 0),
    SureSaat         INT NOT NULL CHECK (SureSaat > 0),
    BaslangicTarihi  DATE NOT NULL,
    Kontenjan        INT NOT NULL CHECK (Kontenjan > 0),
    CONSTRAINT FK_Kurslar_Kategoriler FOREIGN KEY (KategoriID) REFERENCES Kategoriler(KategoriID),
    CONSTRAINT FK_Kurslar_Egitmenler  FOREIGN KEY (EgitmenID)  REFERENCES Egitmenler(EgitmenID)
);

-- Kayıtlar (öğrenci - kurs arasındaki N:M ilişki)
-- BitirmeNotu NULL ise öğrenci kursa devam ediyordur.
CREATE TABLE Kayitlar (
    KayitID      INT IDENTITY(1,1) PRIMARY KEY,
    OgrenciID    INT  NOT NULL,
    KursID       INT  NOT NULL,
    KayitTarihi  DATE NOT NULL DEFAULT GETDATE(),
    BitirmeNotu  INT  NULL CHECK (BitirmeNotu BETWEEN 0 AND 100),
    CONSTRAINT FK_Kayitlar_Ogrenciler FOREIGN KEY (OgrenciID) REFERENCES Ogrenciler(OgrenciID),
    CONSTRAINT FK_Kayitlar_Kurslar    FOREIGN KEY (KursID)    REFERENCES Kurslar(KursID),
    CONSTRAINT UQ_Kayitlar_OgrenciKurs UNIQUE (OgrenciID, KursID)
);
GO

/* ---------------------------------------------------------------------
   VERİLER
   --------------------------------------------------------------------- */

SET IDENTITY_INSERT Kategoriler ON;
INSERT INTO Kategoriler (KategoriID, KategoriAdi) VALUES
(1, N'Yazılım'),
(2, N'Veri Bilimi'),
(3, N'Tasarım'),
(4, N'Yabancı Dil'),
(5, N'Fotoğrafçılık');
SET IDENTITY_INSERT Kategoriler OFF;
GO

SET IDENTITY_INSERT Egitmenler ON;
INSERT INTO Egitmenler (EgitmenID, Ad, Soyad, Brans, Maas, MentorID) VALUES
(1, N'Ahmet', N'Yıldırım', N'Yazılım',     42000, NULL),
(2, N'Selin', N'Aksoy',    N'Veri Bilimi', 45000, NULL),
(3, N'Kerem', N'Doğan',    N'Yazılım',     36000, 1),
(4, N'Buse',  N'Kaya',     N'Tasarım',     34000, 1),
(5, N'Ozan',  N'Polat',    N'Yabancı Dil', 31000, 2),
(6, N'Ceren', N'Arslan',   N'Veri Bilimi', 33000, 2);
SET IDENTITY_INSERT Egitmenler OFF;
GO

SET IDENTITY_INSERT Ogrenciler ON;
INSERT INTO Ogrenciler (OgrenciID, Ad, Soyad, Sehir, Eposta, KayitTarihi) VALUES
(1,  N'Ali',   N'Çınar',  N'İstanbul', N'ali.cinar@mail.com',   '2026-08-20'),
(2,  N'Ayşe',  N'Demir',  N'Ankara',   N'ayse.demir@mail.com',  '2026-08-22'),
(3,  N'Berk',  N'Şimşek', N'İzmir',    N'berk.simsek@mail.com', '2026-08-25'),
(4,  N'Canan', N'Öz',     N'İstanbul', NULL,                    '2026-09-01'),
(5,  N'Deniz', N'Kurt',   N'Bursa',    N'deniz.kurt@mail.com',  '2026-09-03'),
(6,  N'Elif',  N'Yılmaz', N'Ankara',   N'elif.yilmaz@mail.com', '2026-09-05'),
(7,  N'Emre',  N'Aydın',  N'İzmir',    N'emre.aydin@mail.com',  '2026-09-10'),
(8,  N'Gizem', N'Koç',    N'İstanbul', N'gizem.koc@mail.com',   '2026-09-12'),
(9,  N'Hakan', N'Erdem',  N'Antalya',  N'hakan.erdem@mail.com', '2026-09-15'),
(10, N'İrem',  N'Tunç',   N'Ankara',   N'irem.tunc@mail.com',   '2026-10-01'),
(11, N'Murat', N'Er',     N'Bursa',    N'murat.er@mail.com',    '2026-10-02'),
(12, N'Seda',  N'Uçar',   N'İstanbul', N'seda.ucar@mail.com',   '2026-10-10');
SET IDENTITY_INSERT Ogrenciler OFF;
GO

SET IDENTITY_INSERT Kurslar ON;
INSERT INTO Kurslar (KursID, KursAdi, KategoriID, EgitmenID, Ucret, SureSaat, BaslangicTarihi, Kontenjan) VALUES
(1,  N'SQL ile Veritabanı Programlama',      1, 1, 2500, 40, '2026-09-07', 5),
(2,  N'Python''a Giriş',                     1, 3, 1800, 30, '2026-09-14', 6),
(3,  N'Web Programlama (HTML-CSS)',          1, 3, 1500, 24, '2026-10-05', 4),
(4,  N'Veri Analizi ve Görselleştirme',      2, 2, 3200, 36, '2026-09-21', 4),
(5,  N'Makine Öğrenmesi',                    2, 2, 4000, 48, '2026-11-02', 3),
(6,  N'Grafik Tasarım Temelleri',            3, 4, 2000, 28, '2026-10-12', 5),
(7,  N'UI/UX Tasarımı',                      3, 4, 2800, 32, '2026-11-09', 4),
(8,  N'İngilizce B1',                        4, 5, 1200, 60, '2026-09-07', 8),
(9,  N'Almanca A1',                          4, 5, 1100, 60, '2026-10-05', 6),
(10, N'Java ile Nesne Yönelimli Programlama', 1, 1, 2700, 42, '2026-12-07', 5);
SET IDENTITY_INSERT Kurslar OFF;
GO

SET IDENTITY_INSERT Kayitlar ON;
INSERT INTO Kayitlar (KayitID, OgrenciID, KursID, KayitTarihi, BitirmeNotu) VALUES
(1,  1,  1, '2026-08-25', 85),
(2,  1,  4, '2026-09-10', 90),
(3,  2,  1, '2026-08-28', 72),
(4,  2,  8, '2026-09-01', 95),
(5,  3,  2, '2026-09-05', 60),
(6,  3,  1, '2026-09-01', 45),
(7,  4,  6, '2026-09-20', 88),
(8,  4,  7, '2026-10-20', NULL),
(9,  5,  8, '2026-09-03', 78),
(10, 5,  9, '2026-09-25', NULL),
(11, 6,  4, '2026-09-12', 82),
(12, 6,  5, '2026-10-15', NULL),
(13, 7,  2, '2026-09-10', 70),
(14, 7,  3, '2026-09-28', 92),
(15, 8,  6, '2026-10-01', 65),
(16, 8,  1, '2026-09-02', 98),
(17, 9,  8, '2026-09-04', 55),
(18, 9,  5, '2026-10-20', NULL),
(19, 10, 9, '2026-10-02', 80),
(20, 10, 4, '2026-10-03', NULL);
SET IDENTITY_INSERT Kayitlar OFF;
GO

-- Kontrol: Kategoriler 5, Egitmenler 6, Ogrenciler 12, Kurslar 10, Kayitlar 20
SELECT N'Kategoriler' AS Tablo, COUNT(*) AS KayitSayisi FROM Kategoriler
UNION ALL SELECT N'Egitmenler', COUNT(*) FROM Egitmenler
UNION ALL SELECT N'Ogrenciler', COUNT(*) FROM Ogrenciler
UNION ALL SELECT N'Kurslar',    COUNT(*) FROM Kurslar
UNION ALL SELECT N'Kayitlar',   COUNT(*) FROM Kayitlar;
GO
