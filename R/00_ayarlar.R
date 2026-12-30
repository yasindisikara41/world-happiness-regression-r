# 00 - Paketler, ortak ayarlar ve yardımcı fonksiyonlar

library(tidyverse)

TOHUM <- 123

etiketler <- c(
  score      = "Mutluluk skoru",
  gdp        = "Kişi başı gelir",
  social     = "Sosyal destek",
  health     = "Sağlıklı yaşam süresi",
  freedom    = "Özgürlük",
  generosity = "Cömertlik",
  corruption = "Yolsuzluk algısı",
  "gdp:social" = "Gelir x sosyal destek"
)

MAVI    <- "#257de0"
TURUNCU <- "#f47230"
GRI     <- "#8c8c8c"

theme_set(
  theme_minimal(base_size = 12) +
    theme(
      panel.grid.minor = element_blank(),
      plot.title       = element_text(face = "bold"),
      plot.title.position = "plot",
      plot.subtitle    = element_text(colour = "grey35"),
      strip.text       = element_text(face = "bold"),
      legend.position  = "top",
      plot.background  = element_rect(fill = "white", colour = NA)
    )
)

grafik_kaydet <- function(ad, grafik, en = 8, boy = 5) {
  ggsave(file.path("figures", ad), grafik, width = en, height = boy, dpi = 160)
}

tablo_kaydet <- function(ad, tablo) {
  write.csv(tablo, file.path("results", ad), row.names = FALSE, fileEncoding = "UTF-8")
}

rmse   <- function(gercek, tahmin) sqrt(mean((gercek - tahmin)^2))
r_kare <- function(gercek, tahmin) 1 - sum((gercek - tahmin)^2) / sum((gercek - mean(gercek))^2)
