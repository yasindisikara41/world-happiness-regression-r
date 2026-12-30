# 02 - Dağılımlar ve korelasyonlar (yalnızca eğitim kümesi)

library(corrplot)

ozet <- egitim %>%
  pivot_longer(everything(), names_to = "degisken", values_to = "deger") %>%
  group_by(degisken) %>%
  summarise(ortalama = mean(deger), medyan = median(deger), ss = sd(deger),
            min = min(deger), maks = max(deger)) %>%
  mutate(across(where(is.numeric), ~ round(.x, 3)))
cat("\nTanımlayıcı istatistikler:\n"); print(as.data.frame(ozet))
tablo_kaydet("01_tanimlayici_istatistikler.csv", ozet)

g1 <- egitim %>%
  pivot_longer(-score, names_to = "degisken", values_to = "deger") %>%
  mutate(degisken = factor(etiketler[degisken], levels = etiketler[aciklayicilar])) %>%
  ggplot(aes(deger, score)) +
  geom_point(colour = MAVI, alpha = 0.6, size = 1.4) +
  geom_smooth(method = "lm", formula = y ~ x, se = FALSE, colour = TURUNCU, linewidth = 0.9) +
  facet_wrap(~degisken, scales = "free_x") +
  labs(title = "Gelir, sağlık ve sosyal destek mutlulukla en güçlü ilişkili",
       subtitle = "Her nokta bir ülke (eğitim kümesi, 109 ülke)",
       x = "Skora katkı puanı", y = "Mutluluk skoru")
grafik_kaydet("01_iliskiler.png", g1, 9, 5.5)

kor <- cor(egitim)
dimnames(kor) <- list(etiketler[colnames(egitim)], etiketler[colnames(egitim)])
png("figures/02_korelasyon.png", width = 1400, height = 1150, res = 160)
corrplot(kor, method = "color", type = "upper", diag = FALSE, addCoef.col = "black",
         tl.col = "black", tl.srt = 35, mar = c(0, 0, 1, 0),
         col = colorRampPalette(c("#ec4647", "#efefef", "#519ced"))(200))
dev.off()
