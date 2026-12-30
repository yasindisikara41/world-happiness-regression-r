# 01 - Veriyi okuma ve eğitim / test ayrımı

veri <- read.csv("data/2019.csv", fileEncoding = "UTF-8")
names(veri) <- c("rank", "country", "score", "gdp", "social", "health",
                 "freedom", "generosity", "corruption")
stopifnot(nrow(veri) == 156, !anyNA(veri), !anyDuplicated(veri$country))

# DİKKAT: Bu dosyadaki sütunlar ham gelir ya da ham yaşam süresi değildir. Raporun, her etkenin
# mutluluk skoruna katkısı olarak hesapladığı puanlardır. Bu yüzden 0 değeri "eksik veri" değil,
# o etkende en düşük düzey demektir (örneğin Somali'nin gelir katkısı 0).

aciklayicilar <- c("gdp", "social", "health", "freedom", "generosity", "corruption")
sayisal <- veri[c("score", aciklayicilar)]
rownames(sayisal) <- veri$country

set.seed(TOHUM)
idx    <- sample(seq_len(nrow(sayisal)), size = 0.7 * nrow(sayisal))
egitim <- sayisal[idx, ]
test   <- sayisal[-idx, ]
cat("\nEğitim:", nrow(egitim), "ülke | Test:", nrow(test), "ülke\n")

# Etkileşim terimi için merkezileştirme. Ortalamalar yalnızca eğitim kümesinden hesaplanır,
# böylece test kümesinden eğitime bilgi sızmaz.
merkez_degiskenleri <- c("gdp", "social", "health", "freedom")
ortalamalar <- colMeans(egitim[merkez_degiskenleri])

merkezle <- function(d, ort = ortalamalar) {
  d[names(ort)] <- sweep(d[names(ort)], 2, ort)
  d
}
egitim_m <- merkezle(egitim)
test_m   <- merkezle(test)
