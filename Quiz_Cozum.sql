/* =====================================================================
   VERİTABANI YÖNETİM SİSTEMLERİ - DÖNEM SONU QUIZ ÇÖZÜMLERİ
   Veritabanı: KursMerkeziDB
   Not: Önce Quiz_Kurulum.sql dosyasını F5 ile çalıştırın, ardından bu
   dosyayı baştan sona (F5) veya soru soru seçerek çalıştırabilirsiniz.
   ===================================================================== */

USE KursMerkeziDB;
GO

/* =====================================================================
   BÖLÜM A — TEMEL KONULAR (Soru 1–5)
   ===================================================================== */

-- S1
-- a) Yeni öğrenci ekleme (KayitTarihi verilmez; DEFAULT GETDATE() otomatik atanır)
INSERT INTO Ogrenciler (Ad, Soyad, Sehir, Eposta)
VALUES (N'Ozan', N'Şen', N'Eskişehir', N'ozan.sen@mail.com');

-- b) Eklenen öğrencinin şehrini Konya olarak güncelleme
UPDATE Ogrenciler
SET Sehir = N'Konya'
WHERE Eposta = N'ozan.sen@mail.com';

-- c) Eklenen öğrenciyi silme (geri alma adımı)
DELETE FROM Ogrenciler
WHERE Eposta = N'ozan.sen@mail.com';
GO


-- S2
-- Kurs adında "Programlama" geçen ve ücreti 2000 TL'den fazla olan kurslar
SELECT KursAdi, Ucret
FROM Kurslar
WHERE KursAdi LIKE N'%Programlama%'
  AND Ucret > 2000
ORDER BY Ucret DESC;
GO


-- S3
-- a) Başlangıç tarihi Eylül 2026 olan kurslar (BETWEEN kullanarak)
SELECT KursID, KursAdi, BaslangicTarihi
FROM Kurslar
WHERE BaslangicTarihi BETWEEN '2026-09-01' AND '2026-09-30'
ORDER BY BaslangicTarihi ASC;

-- b) Bitirme notu girilmemiş (kursa devam eden) kayıtların sayısı
SELECT COUNT(*) AS DevamEdenKayitSayisi
FROM Kayitlar
WHERE BitirmeNotu IS NULL;
GO


-- S4
-- Metin ve matematik fonksiyonları
-- Not: SureSaat INT olduğu için tamsayı bölmesi hatasını önlemek adına 8.0'a bölünür.
SELECT
    UPPER(KursAdi)              AS BuyukHarfliKursAdi,
    LEN(KursAdi)                AS KarakterSayisi,
    ROUND(Ucret / SureSaat, 2)  AS SaatlikUcret,
    CEILING(SureSaat / 8.0)     AS BitecegiHaftaSayisi
FROM Kurslar;
GO


-- S5
-- Her kategori için kurs sayısı ve ortalama ücret (ortalama ücreti 2000 TL üzeri olanlar)
SELECT
    KategoriID,
    COUNT(*)   AS KursSayisi,
    AVG(Ucret) AS OrtalamaUcret
FROM Kurslar
GROUP BY KategoriID
HAVING AVG(Ucret) > 2000;
GO


/* =====================================================================
   BÖLÜM B — JOIN (Soru 6–9)
   ===================================================================== */

-- S6
-- Bitirme notu 80 ve üzeri olan kayıtlar (INNER JOIN ile)
SELECT
    O.Ad + N' ' + O.Soyad AS OgrenciAdSoyad,
    K.KursAdi,
    E.Ad + N' ' + E.Soyad AS EgitmenAdSoyad,
    Kay.BitirmeNotu
FROM Kayitlar Kay
INNER JOIN Ogrenciler O ON Kay.OgrenciID = O.OgrenciID
INNER JOIN Kurslar K    ON Kay.KursID    = K.KursID
INNER JOIN Egitmenler E ON K.EgitmenID   = E.EgitmenID
WHERE Kay.BitirmeNotu >= 80
ORDER BY Kay.BitirmeNotu DESC;
GO


-- S7
-- a) Hiçbir kursa kaydolmamış öğrenciler (LEFT JOIN)
SELECT O.OgrenciID, O.Ad, O.Soyad
FROM Ogrenciler O
LEFT JOIN Kayitlar Kay ON O.OgrenciID = Kay.OgrenciID
WHERE Kay.KayitID IS NULL;

-- b) Hiç kursu olmayan kategoriler (LEFT JOIN)
SELECT Kat.KategoriID, Kat.KategoriAdi
FROM Kategoriler Kat
LEFT JOIN Kurslar K ON Kat.KategoriID = K.KategoriID
WHERE K.KursID IS NULL;
GO


-- S8
-- a) Her eğitmenin kurslarına yapılmış toplam kayıt sayısı ve toplam ciro
-- Not: Hiç kursu olmayan eğitmenler (Ceren Arslan) ve kaydı olmayan kurslar (Java)
-- nedeniyle LEFT JOIN ve CASE kullanılarak cironun doğru hesaplanması sağlanır.
SELECT
    E.EgitmenID,
    E.Ad + N' ' + E.Soyad AS EgitmenAdSoyad,
    COUNT(Kay.KayitID)    AS ToplamKayitSayisi,
    ISNULL(SUM(CASE WHEN Kay.KayitID IS NOT NULL THEN K.Ucret ELSE 0 END), 0) AS ToplamCiro
FROM Egitmenler E
LEFT JOIN Kurslar K    ON E.EgitmenID = K.EgitmenID
LEFT JOIN Kayitlar Kay ON K.KursID    = Kay.KursID
GROUP BY E.EgitmenID, E.Ad, E.Soyad
ORDER BY ToplamCiro DESC;

-- b) Aynı sorguda yalnızca 4 veya daha fazla kaydı olan eğitmenler
SELECT
    E.EgitmenID,
    E.Ad + N' ' + E.Soyad AS EgitmenAdSoyad,
    COUNT(Kay.KayitID)    AS ToplamKayitSayisi,
    SUM(K.Ucret)          AS ToplamCiro
FROM Egitmenler E
INNER JOIN Kurslar K    ON E.EgitmenID = K.EgitmenID
INNER JOIN Kayitlar Kay ON K.KursID    = Kay.KursID
GROUP BY E.EgitmenID, E.Ad, E.Soyad
HAVING COUNT(Kay.KayitID) >= 4
ORDER BY ToplamCiro DESC;
GO


-- S9
-- a) Her eğitmeni mentorunun adı soyadıyla listeleme (mentoru yoksa '-')
SELECT
    E.Ad + N' ' + E.Soyad               AS EgitmenAdSoyad,
    ISNULL(M.Ad + N' ' + M.Soyad, N'-') AS MentorAdSoyad
FROM Egitmenler E
LEFT JOIN Egitmenler M ON E.MentorID = M.EgitmenID;

-- b) Mentorluk yapan eğitmenler ve kaç eğitmene mentorluk yaptıkları
SELECT
    M.Ad + N' ' + M.Soyad AS MentorAdSoyad,
    COUNT(E.EgitmenID)    AS MentorlukSayisi
FROM Egitmenler M
INNER JOIN Egitmenler E ON E.MentorID = M.EgitmenID
GROUP BY M.EgitmenID, M.Ad, M.Soyad;
GO


/* =====================================================================
   BÖLÜM C — ALT SORGULAR (Soru 10–12)
   ===================================================================== */

-- S10
-- Ücreti tüm kursların ortalama ücretinden yüksek olan kurslar
SELECT KursAdi, Ucret
FROM Kurslar
WHERE Ucret > (SELECT AVG(Ucret) FROM Kurslar)
ORDER BY Ucret DESC;
GO


-- S11
-- a) Selin Aksoy'un verdiği kurslara kayıtlı öğrenciler (JOIN kullanmadan IN ile)
SELECT Ad, Soyad
FROM Ogrenciler
WHERE OgrenciID IN (
    SELECT OgrenciID
    FROM Kayitlar
    WHERE KursID IN (
        SELECT KursID
        FROM Kurslar
        WHERE EgitmenID = (
            SELECT EgitmenID
            FROM Egitmenler
            WHERE Ad = N'Selin' AND Soyad = N'Aksoy'
        )
    )
);

-- b) Hiç öğrencisi olmayan kurslar (NOT EXISTS ile)
SELECT KursID, KursAdi
FROM Kurslar K
WHERE NOT EXISTS (
    SELECT 1
    FROM Kayitlar Kay
    WHERE Kay.KursID = K.KursID
);
GO


-- S12
-- Her kategorinin en pahalı kursu (ilişkili / correlated alt sorgu)
SELECT K1.KategoriID, K1.KursAdi, K1.Ucret
FROM Kurslar K1
WHERE K1.Ucret = (
    SELECT MAX(K2.Ucret)
    FROM Kurslar K2
    WHERE K2.KategoriID = K1.KategoriID
);
GO


/* =====================================================================
   BÖLÜM D — VIEW (Soru 13–14)
   ===================================================================== */

-- S13
-- Kurs doluluk bilgilerini gösteren view oluşturma
CREATE VIEW vw_KursDoluluk AS
SELECT
    K.KursAdi,
    Kat.KategoriAdi,
    E.Ad + N' ' + E.Soyad            AS EgitmenAdSoyad,
    K.Ucret,
    K.Kontenjan,
    COUNT(Kay.KayitID)               AS KayitliOgrenciSayisi,
    K.Kontenjan - COUNT(Kay.KayitID) AS BosKontenjan
FROM Kurslar K
INNER JOIN Kategoriler Kat ON K.KategoriID = Kat.KategoriID
INNER JOIN Egitmenler E    ON K.EgitmenID  = E.EgitmenID
LEFT JOIN Kayitlar Kay     ON K.KursID     = Kay.KursID
GROUP BY K.KursID, K.KursAdi, Kat.KategoriAdi, E.Ad, E.Soyad, K.Ucret, K.Kontenjan;
GO

-- Boş kontenjanı 1 veya daha az olan kursları listeleme
SELECT *
FROM vw_KursDoluluk
WHERE BosKontenjan <= 1;
GO


-- S14
-- Yalnızca Yazılım kategorisindeki (KategoriID = 1) kursları gösteren view
CREATE VIEW vw_YazilimKurslari AS
SELECT KursID, KursAdi, KategoriID, EgitmenID, Ucret, SureSaat, BaslangicTarihi, Kontenjan
FROM Kurslar
WHERE KategoriID = 1
WITH CHECK OPTION;
GO

-- a) Python'a Giriş kursunun ücretini 200 TL artır, kontrol et, sonra eski haline döndür
UPDATE vw_YazilimKurslari
SET Ucret = Ucret + 200
WHERE KursAdi = N'Python''a Giriş';

SELECT KursAdi, Ucret
FROM Kurslar
WHERE KursAdi = N'Python''a Giriş';

UPDATE vw_YazilimKurslari
SET Ucret = Ucret - 200
WHERE KursAdi = N'Python''a Giriş';
GO

-- b) Açıklama:
-- View üzerinden bir kursun KategoriID değerini 2 yapmaya çalışırsak SQL Server
-- hata verir ve güncellemeyi reddeder; çünkü WITH CHECK OPTION, view'ın
-- WHERE KategoriID = 1 koşulunu bozacak güncellemelere izin vermez.
-- (Test komutu: UPDATE vw_YazilimKurslari SET KategoriID = 2 WHERE KursID = 1;)


/* =====================================================================
   BÖLÜM E — KULLANICI TANIMLI FONKSİYONLAR (Soru 15–16)
   ===================================================================== */

-- S15
-- Bitirme notunu harf notuna çeviren skaler fonksiyon (IF ... ELSE kullanarak)
CREATE FUNCTION dbo.fn_HarfNotu (@Not INT)
RETURNS NVARCHAR(20)
AS
BEGIN
    DECLARE @Harf NVARCHAR(20);

    IF @Not IS NULL
        SET @Harf = N'Devam Ediyor';
    ELSE IF @Not >= 90
        SET @Harf = N'AA';
    ELSE IF @Not >= 80
        SET @Harf = N'BA';
    ELSE IF @Not >= 70
        SET @Harf = N'BB';
    ELSE IF @Not >= 60
        SET @Harf = N'CB';
    ELSE IF @Not >= 50
        SET @Harf = N'CC';
    ELSE
        SET @Harf = N'FF';

    RETURN @Harf;
END;
GO

-- Fonksiyonu kullanarak her harf notundan kaç kayıt olduğunu bulma
SELECT
    dbo.fn_HarfNotu(BitirmeNotu) AS HarfNotu,
    COUNT(*)                     AS KayitSayisi
FROM Kayitlar
GROUP BY dbo.fn_HarfNotu(BitirmeNotu);
GO


-- S16
-- Öğrenci ID'sine göre kayıtlı olduğu kursları döndüren satır içi tablo fonksiyonu
CREATE FUNCTION dbo.fn_OgrenciKurslari (@OgrenciID INT)
RETURNS TABLE
AS
RETURN (
    SELECT
        K.KursAdi,
        E.Ad + N' ' + E.Soyad AS EgitmenAdSoyad,
        Kay.KayitTarihi,
        Kay.BitirmeNotu
    FROM Kayitlar Kay
    INNER JOIN Kurslar K    ON Kay.KursID  = K.KursID
    INNER JOIN Egitmenler E ON K.EgitmenID = E.EgitmenID
    WHERE Kay.OgrenciID = @OgrenciID
);
GO

-- a) 1 numaralı öğrencinin kursları
SELECT * FROM dbo.fn_OgrenciKurslari(1);

-- b) 4 numaralı öğrencinin devam ettiği kurslar
SELECT * FROM dbo.fn_OgrenciKurslari(4)
WHERE BitirmeNotu IS NULL;
GO


/* =====================================================================
   BÖLÜM F — STORED PROCEDURE (Soru 17–18)
   ===================================================================== */

-- S17
-- Kelime ve en yüksek ücrete göre arama yapan stored procedure
CREATE PROCEDURE KursAra
    @Kelime   NVARCHAR(100),
    @MaxUcret DECIMAL(10,2) = 5000
AS
BEGIN
    SELECT
        K.KursAdi,
        Kat.KategoriAdi,
        E.Ad + N' ' + E.Soyad AS EgitmenAdSoyad,
        K.Ucret
    FROM Kurslar K
    INNER JOIN Kategoriler Kat ON K.KategoriID = Kat.KategoriID
    INNER JOIN Egitmenler E    ON K.EgitmenID  = E.EgitmenID
    WHERE K.KursAdi LIKE N'%' + @Kelime + N'%'
      AND K.Ucret <= @MaxUcret
    ORDER BY K.Ucret ASC;
END;
GO

-- Test çağrıları
EXEC KursAra N'Tasarım';
EXEC KursAra N'Tasarım', 2500;
GO


-- S18
-- Kontrollü öğrenci kaydı yapan stored procedure
CREATE PROCEDURE KayitEkle
    @OgrenciID INT,
    @KursID    INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Ogrenciler WHERE OgrenciID = @OgrenciID)
    BEGIN
        PRINT N'Öğrenci bulunamadı.';
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM Kurslar WHERE KursID = @KursID)
    BEGIN
        PRINT N'Kurs bulunamadı.';
        RETURN;
    END

    IF EXISTS (SELECT 1 FROM Kayitlar WHERE OgrenciID = @OgrenciID AND KursID = @KursID)
    BEGIN
        PRINT N'Öğrenci bu kursa zaten kayıtlı.';
        RETURN;
    END

    INSERT INTO Kayitlar (OgrenciID, KursID)
    VALUES (@OgrenciID, @KursID);

    PRINT N'Kayıt yapıldı.';
END;
GO

-- Test çağrıları
EXEC KayitEkle 99, 1;
EXEC KayitEkle 1, 1;
EXEC KayitEkle 11, 8;

-- Test sonrası Murat Er'in (OgrenciID = 11) kaydını silme (geri alma)
DELETE FROM Kayitlar
WHERE OgrenciID = 11 AND KursID = 8;
GO


/* =====================================================================
   BÖLÜM G — TRIGGER (Soru 19–20)
   ===================================================================== */

-- S19
-- Kontenjan aşımını engelleyen AFTER INSERT trigger
CREATE TRIGGER trg_KontenjanKontrol
ON Kayitlar
AFTER INSERT
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM Kurslar K
        INNER JOIN (SELECT DISTINCT KursID FROM inserted) I ON K.KursID = I.KursID
        WHERE (SELECT COUNT(*) FROM Kayitlar Kay WHERE Kay.KursID = K.KursID) > K.Kontenjan
    )
    BEGIN
        RAISERROR(N'Kurs kontenjanı dolu!', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

-- Test: Makine Öğrenmesi (KursID = 5, kontenjan 3, şu an 2 kayıt var)
-- Önce Murat Er (11) eklenir -> başarılı (3/3)
INSERT INTO Kayitlar (OgrenciID, KursID) VALUES (11, 5);

-- Sonra Seda Uçar (12) eklenmeye çalışılır -> kontenjan aşıldığı için ROLLBACK + hata
BEGIN TRY
    INSERT INTO Kayitlar (OgrenciID, KursID) VALUES (12, 5);
END TRY
BEGIN CATCH
    PRINT ERROR_MESSAGE();
END CATCH;

-- Test sonrası eklenen kaydı silme (geri alma)
DELETE FROM Kayitlar
WHERE OgrenciID = 11 AND KursID = 5;
GO


-- S20
-- Ücret değişikliklerini kaydeden UcretLog tablosu ve AFTER UPDATE trigger
CREATE TABLE UcretLog (
    LogID            INT IDENTITY(1,1) PRIMARY KEY,
    KursID           INT NOT NULL,
    EskiUcret        DECIMAL(10,2) NOT NULL,
    YeniUcret        DECIMAL(10,2) NOT NULL,
    DegisiklikZamani DATETIME NOT NULL DEFAULT GETDATE()
);
GO

CREATE TRIGGER trg_UcretLog
ON Kurslar
AFTER UPDATE
AS
BEGIN
    INSERT INTO UcretLog (KursID, EskiUcret, YeniUcret, DegisiklikZamani)
    SELECT
        i.KursID,
        d.Ucret,
        i.Ucret,
        GETDATE()
    FROM inserted i
    INNER JOIN deleted d ON i.KursID = d.KursID
    WHERE i.Ucret <> d.Ucret;
END;
GO

-- Test: Almanca A1 ücretini 1250 yap, log tablosunu listele, sonra 1100'e geri döndür
UPDATE Kurslar
SET Ucret = 1250
WHERE KursAdi = N'Almanca A1';

SELECT * FROM UcretLog;

UPDATE Kurslar
SET Ucret = 1100
WHERE KursAdi = N'Almanca A1';
GO
