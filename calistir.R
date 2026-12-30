# Bütün analizi baştan sona çalıştırır (1 dakikadan kısa sürer).
# Önce world-happiness-regression-r.Rproj dosyasını aç, sonra:
# source("calistir.R", encoding = "UTF-8")

adimlar <- c(
  "R/00_ayarlar.R",
  "R/01_veri_hazirlama.R",
  "R/02_kesifsel_analiz.R",
  "R/03_model_secimi.R",
  "R/04_final_model.R",
  "R/05_dogrulama.R",
  "R/06_yorumlama.R"
)

for (adim in adimlar) {
  message("\n>>> ", adim)
  source(adim, encoding = "UTF-8")
}

writeLines(capture.output(sessionInfo()), "results/oturum_bilgisi.txt")
message("\nBitti. Grafikler figures/, tablolar results/ klasöründe.")
