# 03 - Değişken seçimi ve alternatif modeller (yalnızca eğitim kümesi)

# --- Üç adımsal yöntem de aynı modele ulaşıyor mu?
tam <- lm(score ~ ., data = egitim_m)
bos <- lm(score ~ 1, data = egitim_m)
secimler <- list(
  geriye  = step(tam, direction = "backward", trace = 0),
  ileriye = step(bos, direction = "forward", scope = formula(tam), trace = 0),
  iki_yon = step(tam, direction = "both", trace = 0)
)
secilen <- map(secimler, ~ sort(attr(terms(.x), "term.labels")))
stopifnot(length(unique(secilen)) == 1)
cat("\nÜç yöntemin de seçtiği değişkenler:", secilen[[1]], "\n")

# --- Alternatif modeller
temel <- score ~ gdp + social + health + freedom
adaylar <- list(
  "Tam (6 değişken)"       = formula(tam),
  "Temel (4 değişken)"     = temel,
  "Temel + gelir karesi"   = update(temel, . ~ . + I(gdp^2)),
  "Temel + gelir x destek" = update(temel, . ~ . + gdp:social)
)
aday_tablosu <- imap_dfr(adaylar, function(f, ad) {
  m <- lm(f, data = egitim_m)
  data.frame(model = ad, aic = AIC(m), bic = BIC(m), duz_r2 = summary(m)$adj.r.squared)
}) %>% mutate(across(where(is.numeric), ~ round(.x, 3))) %>% arrange(aic)
cat("\nAlternatif modeller:\n"); print(aday_tablosu[, -1])
tablo_kaydet("02_model_karsilastirma.csv", aday_tablosu)

# --- En iyi alt küme: altı değişken ve etkileşim terimi arasından
# Not: En büyük modelin Cp değeri tanımı gereği parametre sayısına eşittir. Bu yüzden
# Cp'nin bilgi vermesi için aday havuzunda seçilen modelden daha büyük modeller de olmalı.
havuz <- egitim_m %>% mutate(gdp_social = gdp * social)
alt   <- summary(leaps::regsubsets(score ~ ., data = havuz, nvmax = 7))
alt_tablosu <- data.frame(
  degisken_sayisi = 1:7,
  duz_r2 = round(alt$adjr2, 4), cp = round(alt$cp, 2), bic = round(alt$bic, 2),
  degiskenler = apply(alt$outmat, 1, function(s) paste(colnames(alt$outmat)[s == "*"], collapse = " + "))
)
cat("\nEn iyi alt kümeler:\n"); print(alt_tablosu[1:4], row.names = FALSE)
cat("Cp ve BIC'e göre en iyi:", alt_tablosu$degiskenler[which.min(alt$bic)], "\n")
tablo_kaydet("03_en_iyi_alt_kume.csv", alt_tablosu)
