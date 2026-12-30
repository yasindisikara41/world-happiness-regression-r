# 04 - Final model, varsayımlar ve etkili ülkeler

library(lmtest)

FINAL <- score ~ gdp * social + health + freedom
final <- lm(FINAL, data = egitim_m)
print(summary(final))

# --- Varsayımlar
cat("Shapiro-Wilk p   :", round(shapiro.test(resid(final))$p.value, 3), "(normallik)\n")
cat("Breusch-Pagan p  :", round(bptest(final)$p.value, 3), "(sabit varyans)\n")
cat("VIF              :\n"); print(round(car::vif(final, type = "terms"), 2))

# Breusch-Pagan sınırda kaldığı için sonuçlar, değişen varyansa dayanıklı (HC3) standart
# hatalarla da kontrol edilir.
saglam <- coeftest(final, vcov. = sandwich::vcovHC(final, type = "HC3"))

# --- Katsayıları karşılaştırabilmek için standartlaştırılmış model
# Ham katsayılar değişkenlerin ölçeğine bağlıdır, büyüklük sıralaması için kullanılamaz.
standart <- lm(FINAL, data = as.data.frame(scale(egitim)))

katsayilar <- data.frame(
  terim     = names(coef(final)),
  katsayi   = coef(final),
  alt       = confint(final)[, 1],
  ust       = confint(final)[, 2],
  p         = summary(final)$coefficients[, 4],
  p_saglam  = saglam[, 4],
  std_beta  = coef(standart)
) %>% mutate(across(where(is.numeric), ~ round(.x, 4)))
cat("\nKatsayılar:\n"); print(katsayilar[, -1])
tablo_kaydet("04_katsayilar.csv", katsayilar)

g3 <- data.frame(terim = names(coef(standart)), beta = coef(standart),
                 alt = confint(standart)[, 1], ust = confint(standart)[, 2]) %>%
  filter(terim != "(Intercept)") %>%
  ggplot(aes(beta, reorder(etiketler[terim], beta))) +
  geom_vline(xintercept = 0, colour = GRI) +
  geom_errorbar(aes(xmin = alt, xmax = ust), orientation = "y", width = 0.15,
                colour = MAVI, linewidth = 0.8) +
  geom_point(colour = MAVI, size = 3) +
  labs(title = "En güçlü ilişki sosyal destekte",
       subtitle = "Standartlaştırılmış katsayılar ve %95 güven aralıkları",
       x = "Bir standart sapmalık artışla skordaki değişim (standart sapma)", y = NULL)
grafik_kaydet("03_katsayilar.png", g3, 8, 3.8)

# --- Tanı grafikleri
tani <- data.frame(tahmin = fitted(final), artik = rstandard(final))
g4 <- bind_rows(
  tani %>% transmute(panel = "Artıklar ve tahminler", x = tahmin, y = artik),
  data.frame(panel = "Normal Q-Q", x = qnorm(ppoints(nrow(tani))), y = sort(tani$artik))
) %>%
  ggplot(aes(x, y)) +
  geom_abline(data = data.frame(panel = "Normal Q-Q", s = 1, k = 0),
              aes(slope = s, intercept = k), colour = TURUNCU, linewidth = 0.8) +
  geom_hline(data = data.frame(panel = "Artıklar ve tahminler", h = 0),
             aes(yintercept = h), colour = TURUNCU, linewidth = 0.8) +
  geom_point(colour = MAVI, alpha = 0.65) +
  facet_wrap(~panel, scales = "free_x") +
  labs(title = "Varsayım kontrolleri", x = NULL, y = "Standartlaştırılmış artık")
grafik_kaydet("04_varsayimlar.png", g4, 9, 4.2)

# --- Etkili gözlemler (Cook uzaklığı, eşik 4 / (n - p))
cook <- sort(cooks.distance(final), decreasing = TRUE)
esik <- 4 / df.residual(final)
etkili <- cook[cook > esik]
cat("\nEtkili ülkeler (eşik ", round(esik, 3), "):\n", sep = ""); print(round(etkili, 3))

# Bu ülkeler veri hatası değil, o yüzden çıkarılmadı. Yine de sonuç onlara mı bağlı?
haric <- lm(FINAL, data = egitim_m[!rownames(egitim_m) %in% names(etkili), ])
etkili_tablosu <- data.frame(terim = names(coef(final)),
                             tum_ulkeler = round(coef(final), 3),
                             etkililer_haric = round(coef(haric), 3),
                             p_haric = round(summary(haric)$coefficients[, 4], 4))
cat("\nEtkili 6 ülke çıkarılınca katsayılar:\n"); print(etkili_tablosu[, -1])
tablo_kaydet("05_etkili_ulkeler_haric.csv", etkili_tablosu)
