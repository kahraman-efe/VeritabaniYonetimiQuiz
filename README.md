# Veritabanı Yönetim Sistemleri — Dönem Sonu Quiz (MSSQL)

Bu depo, **Online Kurs Merkezi (`KursMerkeziDB`)** senaryosu üzerinde MSSQL (T-SQL) ile hazırlanan 20 soruluk dönem sonu quiz kurulum betiğini, çözümlerini ve kavram açıklamalarını içerir.

## Dosyalar

- [`Quiz_Kurulum.sql`](./Quiz_Kurulum.sql): `KursMerkeziDB` veritabanını, 5 tabloyu (`Kategoriler`, `Egitmenler`, `Ogrenciler`, `Kurslar`, `Kayitlar`) ve örnek verileri oluşturur.
- [`Quiz_Cozum.sql`](./Quiz_Cozum.sql): 20 sorunun tamamını (`-- S1` .. `-- S20`) açıklamalı yorum satırları ve geri alma adımlarıyla içerir.

## Kurulum ve Çalıştırma (SSMS)

1. SSMS'te [`Quiz_Kurulum.sql`](./Quiz_Kurulum.sql) dosyasını açın ve **F5** ile baştan sona çalıştırın.
   - Alt pencerede kayıt sayıları `Kategoriler: 5`, `Egitmenler: 6`, `Ogrenciler: 12`, `Kurslar: 10`, `Kayitlar: 20` olarak görünmelidir.
2. Ardından [`Quiz_Cozum.sql`](./Quiz_Cozum.sql) dosyasını açın ve **F5** ile baştan sona (veya soru soru seçerek) çalıştırın.
   - Tekrar sıfırdan çalıştırmak isterseniz önce `Quiz_Kurulum.sql` dosyasını bir kez F5 ile çalıştırarak veritabanını yenileyin.

---

## Bölümler ve Soru Özeti

| Bölüm | Sorular | Kapsam |
|---|---|---|
| **A — Temel Konular** | S1–S5 | `INSERT`, `UPDATE`, `DELETE`, `WHERE`, `LIKE`, `BETWEEN`, `IS NULL`, `UPPER`, `LEN`, `ROUND`, `CEILING`, `GROUP BY`, `HAVING` |
| **B — JOIN** | S6–S9 | `INNER JOIN`, `LEFT JOIN`, `SELF JOIN`, gruplama ve ciro hesaplama |
| **C — Alt Sorgular** | S10–S12 | Skaler alt sorgu, `IN` (JOIN'siz), `NOT EXISTS`, ilişkili (correlated) alt sorgu |
| **D — VIEW** | S13–S14 | `CREATE VIEW`, doluluk hesaplama, `WITH CHECK OPTION` |
| **E — Fonksiyonlar** | S15–S16 | Skaler fonksiyon (`IF ... ELSE`), satır içi tablo fonksiyonu (`RETURNS TABLE`) |
| **F — Stored Procedure** | S17–S18 | Varsayılan parametreli SP, kontrollü `INSERT` yapan SP |
| **G — Trigger** | S19–S20 | `AFTER INSERT` + `ROLLBACK` ile kontenjan kontrolü, `AFTER UPDATE` + `inserted`/`deleted` ile ücret loglama |

---

## Önemli MSSQL Kavramları Sözlüğü

### Veritabanı Nesneleri
- **`VIEW` (Görünüm):** Karmaşık `SELECT` sorgularını sanal tablo gibi saklar; veri tutmaz, her çağrıldığında güncel veriyi gösterir.
- **`WITH CHECK OPTION`:** View üzerinden yapılan `INSERT`/`UPDATE` işlemlerinin, view'ın `WHERE` koşulunu bozmasını engeller.
- **Skaler `FUNCTION`:** Tek bir değer döndüren kullanıcı tanımlı fonksiyon (`dbo.fn_HarfNotu(...)`).
- **Inline Table `FUNCTION`:** Tablo döndüren (`RETURNS TABLE`) parametreli fonksiyon (`FROM dbo.fn_OgrenciKurslari(1)`).
- **`STORED PROCEDURE` (Saklı Yordam):** Parametre alabilen, kontrollü `INSERT`/`UPDATE` ve iş mantığı çalıştıran kayıtlı kod bloğu (`EXEC` ile çağrılır).
- **`TRIGGER` (Tetikleyici):** Tabloda `INSERT`, `UPDATE` veya `DELETE` olduğunda otomatik tetiklenen kod bloğu.
- **`inserted` / `deleted`:** Trigger içinde SQL Server tarafından otomatik oluşturulan geçici tablolar (`inserted` yeni veriyi, `deleted` eski/silinen veriyi tutar).
- **`ROLLBACK TRANSACTION` & `RAISERROR`:** Kural ihlalinde (ör. kontenjan dolduğunda) işlemi geri alır ve özel hata mesajı döndürür.

### Sorgu ve T-SQL Detayları
- **`GO`:** SSMS batch (toplu iş) ayırıcısıdır. `CREATE VIEW/FUNCTION/PROCEDURE/TRIGGER` gibi ifadelerin kendi bloğunda tek başına çalışmasını ve yeni oluşturulan nesnelerin hemen altında kullanılabilmesini sağlar.
- **`N'...'`:** Metnin Unicode (`NVARCHAR`) olduğunu belirtir; Türkçe karakterlerin (`ğ, ü, ş, ı, İ, ö, ç`) bozulmasını önler.
- **`WHERE` vs `HAVING`:** `WHERE` gruplamadan önce satırları, `HAVING` ise `GROUP BY` sonrası grupları filtreler.
- **`INNER JOIN` / `LEFT JOIN` / `SELF JOIN`:** Sırasıyla yalnızca eşleşenleri, soldaki tüm kayıtları (eşleşmeyenler `NULL`), ve tablonun kendisiyle birleşimini getirir.
- **`ISNULL(a, b)` & `CASE WHEN`:** `NULL` değerleri varsayılan değerle değiştirir ve sorgu içinde koşullu değer hesaplar.
- **`TRY ... CATCH`:** Beklenen hataları yakalayarak betiğin kesilmeden devam etmesini sağlar.
