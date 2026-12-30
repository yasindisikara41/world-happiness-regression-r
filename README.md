# Ülkelerin Mutluluğunu Ne Açıklıyor? (R)

**Türkçe** | [English](README.en.md)

2019 Dünya Mutluluk Raporu'ndaki 156 ülkenin mutluluk skorunu çoklu doğrusal regresyonla inceleyen bir R projesi. Değişken seçimi, etkileşim terimi, varsayım kontrolleri ve modelin yeni ülkelerdeki başarısı adım adım ele alınıyor.

## Öne çıkan sonuçlar

- **Mutlulukla en güçlü ilişkili etken sosyal destek.** Standartlaştırılmış katsayısı 0,41; onu gelir (0,26), sağlık (0,26) ve özgürlük (0,20) izliyor.
- **Gelirin ilişkisi sosyal desteğe bağlı.** Sosyal desteği yüksek ülkelerde gelirin eğimi 1,20; düşük olanlarda 0,23 ve sıfırdan ayırt edilemiyor.
- **Bu bulgu sağlam:** Etkileşim terimi, verinin 1.000 farklı rastgele ayrımının hepsinde anlamlı çıktı.
- **Model skordaki değişimin yaklaşık %79'unu açıklıyor** (çapraz doğrulama R² 0,79; ortalama hata 0,51 puan).

![Gelir ve sosyal destek etkileşimi](figures/06_etkilesim.png)

## Veri

[World Happiness Report 2019](https://worldhappiness.report/ed/2019/), [Kaggle](https://www.kaggle.com/datasets/unsdsn/world-happiness) sürümü (CC0). 156 ülke, eksik değer yok.

> **Önemli ayrıntı:** Dosyadaki sütunlar ham gelir ya da yaşam süresi değil, raporun her etken için hesapladığı **skora katkı puanlarıdır**. Bu yüzden katsayılar "gelir 1 dolar artarsa" diye okunamaz, 0 değeri de eksik veri değil, en düşük düzey demektir.

## Yöntem

| Adım | Yapılanlar |
|---|---|
| Değişken seçimi | Geriye, ileriye ve iki yönlü adımsal seçim; en iyi alt küme (Cp, BIC) |
| Alternatif modeller | Kareli ve etkileşimli modeller, AIC ve çapraz doğrulama ile karşılaştırma |
| Merkezileştirme | Etkileşim teriminin yarattığı çoklu bağlantıyı azaltmak için |
| Varsayımlar | Shapiro-Wilk, Breusch-Pagan, VIF, Cook uzaklığı |
| Sağlamlık | Dayanıklı (HC3) standart hatalar, etkili ülkeler çıkarılarak tekrar |
| Doğrulama | %70/%30 ayrım, 1.000 rastgele ayrım, 100 tekrarlı 10 katlı çapraz doğrulama |

Üç adımsal yöntem de cömertlik ve yolsuzluk algısını eledi.

## Model karşılaştırması

| Model | AIC (eğitim) | CV RMSE | CV R² |
|---|---|---|---|
| **Temel + gelir x sosyal destek** | **182,4** | **0,513** | **0,786** |
| Temel + gelirin karesi | 190,6 | 0,533 | 0,769 |
| Temel (gelir, destek, sağlık, özgürlük) | 192,3 | 0,550 | 0,754 |
| Tam (6 değişken) | 195,4 | 0,552 | 0,753 |

## Final model

![Standartlaştırılmış katsayılar](figures/03_katsayilar.png)

| Terim | Katsayı | %95 güven aralığı | p | Std. katsayı |
|---|---|---|---|---|
| Sabit | 5,16 | 5,03 – 5,29 | < 0,001 | |
| Gelir | 0,71 | 0,20 – 1,22 | 0,007 | 0,26 |
| Sosyal destek | 1,45 | 0,84 – 2,06 | < 0,001 | 0,41 |
| Sağlıklı yaşam süresi | 1,13 | 0,36 – 1,89 | 0,004 | 0,26 |
| Özgürlük | 1,51 | 0,71 – 2,32 | < 0,001 | 0,20 |
| Gelir x sosyal destek | 1,54 | 0,65 – 2,42 | < 0,001 | 0,18 |

Ham katsayılara bakınca özgürlük (1,51) en önemli etken gibi görünüyor. Bu bir ölçek yanılgısı: özgürlük puanı dar bir aralıkta değişiyor. Standartlaştırınca dört etken arasında **son sıraya** düşüyor.

**Varsayımlar:** Artıklar normal dağılıma uyuyor (p = 0,26). Sabit varyans testi sınırda (p = 0,07), bu yüzden dayanıklı standart hatalarla da kontrol edildi; bütün terimler anlamlı kaldı. Botsvana ve Ruanda başta olmak üzere etkili altı ülke çıkarıldığında da sonuç değişmiyor.

## Tek bir test sonucu yanıltabilir

![1.000 ayrımda test başarısı](figures/05_ayrim_dagilimi.png)

İlk eğitim/test ayrımında test R² 0,85 çıktı, yani eğitimden (0,78) bile iyi. Aynı işlemi 1.000 farklı ayrımla tekrarlayınca bunun şanslı bir ayrım olduğu görüldü: ayrımların yalnızca %4'ü bu kadar iyi. Gerçekçi beklenti **0,78**, olası aralık 0,66 – 0,87.

## Modelin yanıldığı ülkeler

![Ülke tahminleri](figures/07_ulkeler.png)

- **Beklenenden mutlu:** Pakistan, Benin, Fildişi Sahili, Guatemala, El Salvador
- **Beklenenden mutsuz:** Botsvana, Ruanda, Sri Lanka, Tanzanya, Malavi
- **Türkiye** tahmine yakın: gerçek 5,37, tahmin 5,55.

## Kendin çalıştır

1. Repoyu indir ve `world-happiness-regression-r.Rproj` dosyasını RStudio ile aç.
2. Paketleri kur (bir kere): `source("paketler.R", encoding = "UTF-8")`
3. Analizi çalıştır: `source("calistir.R", encoding = "UTF-8")`

Bir dakikadan kısa sürer.

```
├── calistir.R        Bütün analizi çalıştırır
├── paketler.R        Gerekli paketleri kurar
├── R/                00-06 numaralı analiz adımları
├── data/             Veri seti
├── figures/          Grafikler
└── results/          Sonuç tabloları (CSV)
```

## Sınırlılıklar

- Sonuçlar ilişki gösteriyor, neden-sonuç değil. "Sosyal desteği artırmak mutluluğu artırır" bu veriden çıkarılamaz.
- Açıklayıcı değişkenler raporun kendi modelinden türetilmiş katkı puanları. Ham değerlerle kurulan bir model daha doğrudan yorumlanabilir.
- Veri tek bir yıla ait ve ülke ortalamalarından oluşuyor, bireyler hakkında bir şey söylemez.

## Kaynak

Helliwell, J., Layard, R., & Sachs, J. (2019). *World Happiness Report 2019*. New York: Sustainable Development Solutions Network.

*Regresyon dersinde bir grup ödevi olarak başladı. Bu sürümde kod yeniden düzenlendi, yorumlar düzeltildi, sağlamlık ve doğrulama analizleri eklendi.*

**Yasin Dişikara** · [GitHub](https://github.com/yasindisikara41)
