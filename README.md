# Perakende Satış Performansı Analizi

45 mağazanın satışlarını inceleyen bir veri analizi portföy projesi. Satış trendleri, mağaza ve departman performansı, özel tatil haftaları ve en sert satış düşüşleri SQLite ile analiz edildi. Power BI raporu tarih, mağaza tipi, mağaza ve departmana göre keşif için hazırlandı.

| Gösterge | Sonuç |
| --- | ---: |
| Toplam satış | 6,74 milyar USD |
| Satış kapsamı | 45 mağaza, 81 departman, 143 hafta |
| Gözlem aralığı | 5 Şubat 2010 – 26 Ekim 2012 |
| Tatil işaretli haftalarda ortalama mağaza satışı | Normal haftalara göre %7,84 daha yüksek |

[Ayrıntılı bulgular ve iş önerileri](docs/bulgular.md) · [Excel ön analizi](docs/excel.md) · [Kaggle veri kaynağı](https://www.kaggle.com/datasets/manjeetsingh/retaildataset)

## Projeyi çalıştırma

1. Kaggle arşivinden `sales data-set.csv`, `stores data-set.csv` ve `Features data set.csv` dosyalarını `data/raw/` klasörüne çıkar.
2. Proje kökünde `python run_analysis.py` çalıştır. Python 3.10 veya üstü yeterli. Betik `sql/01_model.sql` ile SQLite modelini kurar, `sql/02_analysis.sql` sorgularını çalıştırır ve CSV sonuçlarını `data/processed/` altına yazar.
3. Power BI Desktop’ta [Retail.pbip](powerbi/Retail.pbip) dosyasını aç. **Giriş → Verileri dönüştür → Parametreleri düzenle** menüsünde `DataFolder` değerini kendi `data/processed` klasörünün tam yolu yap, sonra **Yenile**. Projeyi komut satırından yenilemek için önce aynı Python komutunu yeniden çalıştır.
4. **Satış performansı** sayfasında filtreleri kullan. Tüm filtreler temizken toplam satışın SQL’deki `data_quality.csv` ile eşleştiğini kontrol et. **Satış düşüşleri** sayfası zincirin tamamında en sert on haftalık düşüşü ve ilgili ekonomik göstergeleri gösterir.

Power BI kaynakları `.pbip`, PBIR ve TMDL biçiminde sürümlenir. Ham CSV’ler, üretilen CSV’ler ve yerel Power BI önbelleği `.gitignore` kapsamındadır. [Power BI proje biçimi](https://learn.microsoft.com/en-us/power-bi/developer/projects/projects-overview)

## Veri modeli ve ölçümler

| Tablo | Bir satırın anlamı | Anahtar |
| --- | --- | --- |
| `sales` | Bir departmanın bir mağaza ve haftadaki satışı | `store_id, department_id, week_date` |
| `stores` | Bir mağazanın tipi ve büyüklüğü | `store_id` |
| `features` | Bir mağaza ve haftanın ekonomik ve takvim göstergeleri | `store_id, week_date` |

- **Haftalık ve aylık satış.** `SUM(sales_cents)` toplamıdır. Cuma tarihi haftanın ayını belirler. Aylık SQL çıktısı toplamın yanında gözlenen hafta sayısını ve haftalık ortalamayı verir.
- **Mağaza performansı.** Toplam satışla sıralanır. SQL çıktısında büyüklük başına haftalık satış da hesaplanır.
- **Departman payı.** Departman satışı, karşılaştırma kapsamındaki toplam satışa bölünür. Power BI’da seçili departmanlar paydanın kapsamını belirler.
- **Tatil karşılaştırması.** Satış önce mağaza ve hafta düzeyinde toplanır, sonra `IsHoliday` gruplarında ortalaması alınır. Tarih aralığı 2012’nin sonundaki tatilleri kapsamıyor.
- **Haftalık düşüş.** Bir haftanın satışı tam yedi gün önceki haftayla karşılaştırılır. Ekonomik göstergeler mağaza başına eşit ağırlıklıdır. Eksik indirim verileri `NULL` kalır ve 1.285 negatif satış satırı toplamda korunur.

## SQL alıştırması

`sql/02_analysis.sql` dosyasındaki ilk sorguyu incele. Önce `chain_week` tablosundan haftalık toplamı getir. Ardından `LEFT JOIN week_change` ekleyerek önceki haftaya göre değişimi göster. İlk haftanın değişim değerinin boş kalmasını kontrol et ve bir önceki hafta yokken yüzde hesaplamanın neden mümkün olmadığını kendi cümlenle açıkla.

## GitHub’a yükleme

GitHub’da boş bir `retail-sales-analysis` deposu oluştur. Proje kökünde şu komutları çalıştır ve `KULLANICI_ADIN` kısmını değiştir.

```powershell
git init -b main
git add .gitignore README.md run_analysis.py sql docs powerbi
git status --short
git commit -m "Add retail sales performance analysis"
git remote add origin https://github.com/KULLANICI_ADIN/retail-sales-analysis.git
git push -u origin main
```

`git status --short` çıktısında `data/raw` ve `data/processed` altında dosya görünmemeli. Son kontrol için GitHub’da README’yi açıp SQL ve Power BI bağlantılarını izle.
