# Analiz bulguları ve iş önerileri

Analiz 421.570 satış satırı içeriyor. Kaynak satış, mağaza-hafta ve zincir-hafta toplamları **6.737.218.987,11 USD** ile eşleşiyor. Aşağıdaki sonuçlar `sql/02_analysis.sql` çalıştırıldığında elde edilir. [Kaggle veri kaynağı](https://www.kaggle.com/datasets/manjeetsingh/retaildataset)

## Beş iş sorusu

| İş sorusu | Bulgular |
| --- | --- |
| Satışlar haftalık ve aylık nasıl değişiyor? | En yüksek iki hafta 24 Aralık 2010 (80,93 milyon USD) ve 23 Aralık 2011 (77,00 milyon USD). Aralık 2010 ve Aralık 2011, sırasıyla 288,76 ve 288,08 milyon USD ile en yüksek toplamlı aylar. İkisi de beş gözlem haftası içeriyor. Ocak 2011’in haftalık ortalaması 40,93 milyon USD ile incelenen ayların en düşüğü. |
| Hangi mağazalar en yüksek ve en düşük satışa sahip? | 20 numaralı mağaza 301,40 milyon USD ile en yüksek, 33 numaralı mağaza 37,16 milyon USD ile en düşük. Her ikisinin de 143 gözlem haftası var. Kaynak büyüklük birimi başına haftalık satışları sırasıyla 10,34 ve 6,55 USD. |
| Hangi departmanlar en fazla katkıyı sağlıyor? | 92 (%7,18), 95 (%6,67) ve 38 (%5,84) numaralı departmanlar toplam satışın yaklaşık %19,69’unu oluşturuyor. Üç departman da 45 mağazada satış kaydına sahip. |
| Tatil dönemlerinde satış nasıl değişiyor? | 10 tatil işaretli haftada mağaza başına ortalama satış 1,123 milyon USD. Diğer 133 haftada 1,041 milyon USD. Fark %7,84. En yüksek iki Aralık haftasının `IsHoliday` değeri 0. Bu yüzden işaretli haftalara ek olarak Aralık zirvelerini kendi tarihleriyle incelemek gerekiyor. |
| Satışların düştüğü dönemlerde hangi faktörler öne çıkıyor? | En sert dört düşüşün tamamı iki yılda Kasım sonu veya Aralık sonunda gerçekleşti. İki Aralık zirvesinden sonraki haftalarda satış %50,04 ve %40,20 geriledi. En sert on düşüş haftasının ikisi bir önceki hafta tatil işaretliydi (%20). Diğer 132 geçişte bu oran %6,1. Takvim ve önceki haftanın olağanüstü güçlü satışları, daha ayrıntılı inceleme için ilk adaylar. |

En sert on düşüş haftasında ortalama haftalık sıcaklık değişimi -0,93, yakıt fiyatı değişimi +0,013, TÜFE değişimi +0,079 ve işsizlik değişimi 0,000. Diğer geçişlerde bu değerler sırasıyla +0,27, +0,007, +0,062 ve -0,013. Bu betimleyici karşılaştırmada mevsim, bölge ve promosyonlar aynı anda kontrol edilmedi. İndirim alanlarında Kasım 2011 öncesi veri yok ve sonrasında kapsama değişiyor. Nedensel bir yorum için daha ayrıntılı tasarım ve ek veri gerekir. [Kaggle veri sözlüğü](https://www.kaggle.com/datasets/manjeetsingh/retaildataset)

## Öncelikli iş önerileri

| Öncelik | Eylem | Pilot ölçümü |
| --- | --- | --- |
| 1 | Kasım sonu ve Aralık zirvesi için mağaza bazlı stok ve vardiya planı yap. 92, 95 ve 38 numaralı departmanlarla başla. Zirveden sonraki hafta sipariş planını ayrı yap. | Stokta yok oranı, fazla stok ve mağaza-hafta satışı. Aynı takvim haftalarındaki benzer mağazaları karşılaştır. |
| 2 | 33 numaralı mağazayı benzer tip ve büyüklükteki mağazalarla karşılaştır. Ürün bulunurluğu ve ürün karmasını inceleyip tek bir iyileştirmeyi pilot olarak dene. | Büyüklük başına haftalık satış ve brüt kâr. Brüt kâr için maliyet verisi topla. |
| 3 | Haftalık hedeflerde önceki hafta ve önceki yılın benzer takvim haftasını birlikte kullan. Tatil, tatil öncesi ve tatil sonrası haftaları ayrı planla. | Haftalık tahmin hatası ve aynı takvim haftasına göre satış farkı. |

Veri setinde stok seviyesi, mağaza trafiği ve maliyet bulunmadığı için bu metrikler önerilen pilotlara aittir. Departman ve mağaza kimlikleri anonimdir.
