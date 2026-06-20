# CRM & Cybersecurity Incident Tracker Database Project

Bu proje; müşteri yönetim sistemleri (CRM) ve siber güvenlik olay takibi süreçlerini simüle eden, içerisinde gelişmiş ilişkisel veritabanı kısıtlamaları (Constraints), Tetikleyiciler (Triggers), Sanal Görünümler (Views), Fonksiyonlar (Functions), Saklı Yordamlar (Procedures) ve büyük veri indeks performans testleri (Explain Analyze) barındıran kurumsal ölçekli bir MySQL veritabanı mimarisidir.

## Özellikler

- **Gelişmiş İlişkisel Veri Entegrasyonu:** Müşteri, fatura, ödeme, stok hareketleri ve destek talepleri arasında kurumsal düzeyde Foreign Key mimarisi.
- **Otomasyon ve Güvenlik Fedaileri (Triggers):** Fiyat değişikliklerini anlık loglayan, sipariş anında stoktan otomatik düşen ve e-posta format güvenliği sağlayan tetikleyici sistemleri.
- **Büyük Veri Performans Testleri:** Prosedürler (Procedures) ile tek komutla 10.000+ test verisi üretimi ve `EXPLAIN ANALYZE` yardımıyla İndeks Öncesi/Sonrası maliyet performans analizleri.

## Klasör Yapısı ve Kurulum Sıralaması

Veritabanını sıfırdan sorunsuz ayağa kaldırmak için klasördeki SQL dosyalarını şu sıra ile koşturunuz:
1. `01_schema/001_create_tables.sql` -> Boş şema ve tabloların inşası
2. `01_schema/002_create_indexes.sql` -> Performans fihristlerinin çakılması
3. `01_schema/003_create_views.sql` -> Hazır sanal rapor şablonları
4. `01_schema/004_create_functions.sql` -> KDV ve biçimlendirme fonksiyonları
5. `01_schema/005_create_triggers.sql` -> Stok otomasyon tetikleyicileri ve veri fabrikası prosedürü
6. `02_seed/` -> İçerideki tüm başlangıç verilerinin ve 10.000 sahte test verisinin içeriye üflenmesi (`seed_orders.sql` en son çalıştırılmalıdır)