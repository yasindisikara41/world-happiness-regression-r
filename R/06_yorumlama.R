# 06 - Etkileşim ne anlatıyor? Hangi ülkeler beklenenden farklı?

library(ggrepel)

# --- Gelirin etkisi sosyal desteğe göre değişiyor
ss <- sd(egitim$social)
duzeyler <- c("Düşük (-1 ss)" = -ss, "Ortalama" = 0, "Yüksek (+1 ss)" = ss)
b <- coef(final); V <- vcov(final)
egimler <- imap_dfr(duzeyler, function(s, ad) {
  e  <- b[["gdp"]] + b[["gdp:social"]] * s
  sh <- sqrt(V["gdp", "gdp"] + s^2 * V["gdp:social", "gdp:social"] + 2 * s * V["gdp", "gdp:social"])
  data.frame(sosyal_destek = ad, gelir_egimi = e,
             alt = e - qt(.975, df.residual(final)) * sh,
             ust = e + qt(.975, df.residual(final)) * sh)
}) %>% mutate(across(where(is.numeric), ~ round(.x, 2)))
cat("\nGelirin eğimi (düşük, ortalama, yüksek destek):\n"); print(egimler[, -1])
tablo_kaydet("08_gelir_egimi.csv", egimler)

# Çizgiler yalnızca o destek düzeyine yakın ülkelerin bulunduğu gelir aralığında çizilir
izgara <- imap_dfr(duzeyler, function(s, ad) {
  yakin <- abs(egitim_m$social - s) < ss / 2
  data.frame(gdp = seq(min(egitim_m$gdp[yakin]), max(egitim_m$gdp[yakin]), length.out = 50),
             social = s, health = 0, freedom = 0, duzey = ad)
})
izgara <- cbind(izgara, predict(final, izgara, interval = "confidence")) %>%
  mutate(gelir = gdp + ortalamalar[["gdp"]], duzey = factor(duzey, levels = names(duzeyler)))
g6 <- ggplot(izgara, aes(gelir, fit, colour = duzey, fill = duzey)) +
  geom_ribbon(aes(ymin = lwr, ymax = upr), alpha = 0.15, colour = NA) +
  geom_line(linewidth = 1.2) +
  scale_colour_manual(values = c(GRI, MAVI, TURUNCU), name = "Sosyal destek") +
  scale_fill_manual(values = c(GRI, MAVI, TURUNCU), name = "Sosyal destek") +
  labs(title = "Gelir-mutluluk ilişkisi, sosyal destek yüksekken daha güçlü",
       subtitle = "Sağlık ve özgürlük ortalamadayken modelin tahmini, %95 güven bandı",
       x = "Gelirin skora katkı puanı", y = "Tahmin edilen mutluluk skoru")
grafik_kaydet("06_etkilesim.png", g6, 8, 5)

# --- Ülkeler: çapraz doğrulama tahminleri (hiçbir ülke kendi tahmininde kullanılmadı)
ulke <- data.frame(country = veri$country, gercek = sayisal$score,
                   tahmin = rowMeans(cv_tahmin[["Temel + gelir x destek"]])) %>%
  mutate(fark = gercek - tahmin) %>%
  arrange(desc(fark)) %>%
  mutate(across(where(is.numeric), ~ round(.x, 3)))
cat("\nBeklenenden mutlu:\n");  print(head(ulke, 6), row.names = FALSE)
cat("\nBeklenenden mutsuz:\n"); print(tail(ulke, 6), row.names = FALSE)
cat("\nSeçilen ülkeler:\n")
print(filter(ulke, country %in% c("Finland", "Turkey", "South Sudan")), row.names = FALSE)
tablo_kaydet("09_ulke_tahminleri.csv", ulke)

turkce <- c(Finland = "Finlandiya", Turkey = "Türkiye", "South Sudan" = "Güney Sudan",
            Botswana = "Botsvana", Rwanda = "Ruanda", Tanzania = "Tanzanya",
            "Sri Lanka" = "Sri Lanka", Pakistan = "Pakistan", Benin = "Benin", Syria = "Suriye",
            Guatemala = "Guatemala", "Costa Rica" = "Kosta Rika", Mexico = "Meksika",
            "Ivory Coast" = "Fildişi Sahili", Nicaragua = "Nikaragua", Israel = "İsrail",
            Denmark = "Danimarka", Swaziland = "Esvatini", "Hong Kong" = "Hong Kong",
            Singapore = "Singapur", India = "Hindistan", Haiti = "Haiti",
            "Central African Republic" = "Orta Afrika Cum.", Morocco = "Fas")
one <- unique(c(head(ulke$country, 5), tail(ulke$country, 5), "Finland", "Turkey", "South Sudan"))
g7 <- ulke %>%
  mutate(etiket = ifelse(country %in% one, coalesce(turkce[country], country), "")) %>%
  ggplot(aes(tahmin, gercek)) +
  geom_abline(colour = GRI, linetype = "dashed") +
  geom_point(aes(colour = etiket != ""), size = 1.9, alpha = 0.8) +
  geom_text_repel(aes(label = etiket), size = 3.5, max.overlaps = Inf, seed = 1,
                  min.segment.length = 0.2, box.padding = 0.45) +
  scale_colour_manual(values = c(MAVI, TURUNCU), guide = "none") +
  coord_equal() +
  labs(title = "Model hangi ülkelerde yanılıyor?",
       subtitle = "Çizginin üstündekiler beklenenden mutlu, altındakiler beklenenden mutsuz",
       x = "Tahmin edilen skor (çapraz doğrulama)", y = "Gerçek skor")
grafik_kaydet("07_ulkeler.png", g7, 7.5, 7.5)
