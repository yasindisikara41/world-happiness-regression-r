# 05 - Model yeni ülkelerde ne kadar iyi? Tek ayrım, 1.000 ayrım ve çapraz doğrulama

# --- Projenin kullandığı tek ayrım
tek <- data.frame(
  kume = c("egitim", "test"),
  r2   = c(r_kare(egitim$score, fitted(final)), r_kare(test$score, predict(final, test_m))),
  rmse = c(rmse(egitim$score, fitted(final)), rmse(test$score, predict(final, test_m)))
)
cat("\nTek ayrım:\n"); print(tek, digits = 3)

# --- Test sonucu eğitimden iyi çıktı. Gerçek başarı mı, şanslı ayrım mı?
set.seed(1)
tekrar <- map_dfr(1:1000, function(i) {
  s <- sample(nrow(sayisal), nrow(egitim))
  m <- lm(FINAL, data = merkezle(sayisal[s, ], colMeans(sayisal[s, merkez_degiskenleri])))
  p <- predict(m, merkezle(sayisal[-s, ], colMeans(sayisal[s, merkez_degiskenleri])))
  data.frame(r2 = r_kare(sayisal$score[-s], p), rmse = rmse(sayisal$score[-s], p),
             etkilesim_p = summary(m)$coefficients["gdp:social", 4])
})
cat("\n1.000 rastgele ayrımda test R2: medyan", round(median(tekrar$r2), 3),
    "| %95 aralık", round(quantile(tekrar$r2, c(.025, .975)), 3), "\n")
cat("Test RMSE medyanı:", round(median(tekrar$rmse), 3), "\n")
cat("Raporlanan ayrımdan iyi ya da eşit olanların oranı: %",
    round(mean(tekrar$r2 >= tek$r2[2]) * 100, 1), "\n")
cat("Etkileşimin anlamlı olduğu ayrım sayısı:", sum(tekrar$etkilesim_p < 0.05), "/ 1000\n")

g5 <- ggplot(tekrar, aes(r2)) +
  geom_histogram(bins = 45, fill = MAVI, colour = "white", linewidth = 0.2) +
  geom_vline(xintercept = median(tekrar$r2), linewidth = 0.9) +
  geom_vline(xintercept = tek$r2[2], colour = TURUNCU, linewidth = 1.1) +
  annotate("text", x = median(tekrar$r2) - 0.006, y = Inf, vjust = 1.6, hjust = 1,
           label = sprintf("Medyan %.2f", median(tekrar$r2))) +
  annotate("text", x = tek$r2[2] + 0.006, y = Inf, vjust = 1.6, hjust = 0,
           label = sprintf("Tek ayrım %.2f", tek$r2[2])) +
  scale_x_continuous(expand = expansion(mult = c(0.02, 0.08))) +
  labs(title = "Tek bir eğitim/test ayrımı yanıltabilir",
       subtitle = "Aynı modelin 1.000 farklı rastgele ayrımdaki test başarısı",
       x = expression("Test " * R^2), y = "Ayrım sayısı")
grafik_kaydet("05_ayrim_dagilimi.png", g5, 8, 4.4)

# --- 10 katlı çapraz doğrulama, 100 tekrar: karmaşık model gerçekten daha mı iyi?
capraz <- function(formul, kat) {
  p <- numeric(nrow(sayisal))
  for (k in unique(kat)) {
    ort <- colMeans(sayisal[kat != k, merkez_degiskenleri])
    p[kat == k] <- predict(lm(formul, merkezle(sayisal[kat != k, ], ort)),
                           merkezle(sayisal[kat == k, ], ort))
  }
  p
}
set.seed(1)
katlar <- replicate(100, sample(rep(1:10, length.out = nrow(sayisal))), simplify = FALSE)
cv_tahmin <- map(adaylar, function(f) sapply(katlar, function(k) capraz(f, k)))
cv_tablosu <- imap_dfr(cv_tahmin, function(p, ad) {
  data.frame(model = ad,
             cv_rmse = round(mean(apply(p, 2, function(t) rmse(sayisal$score, t))), 3),
             cv_r2   = round(mean(apply(p, 2, function(t) r_kare(sayisal$score, t))), 3))
}) %>% arrange(cv_rmse)
cat("\nÇapraz doğrulama:\n"); print(cv_tablosu[, -1])
tablo_kaydet("06_capraz_dogrulama.csv", cv_tablosu)
tablo_kaydet("07_ayrim_ozeti.csv", data.frame(
  olcut = c("tek_ayrim_test_r2", "medyan_test_r2", "alt_2.5", "ust_97.5", "medyan_test_rmse"),
  deger = round(c(tek$r2[2], median(tekrar$r2), quantile(tekrar$r2, c(.025, .975)),
                  median(tekrar$rmse)), 3)))
