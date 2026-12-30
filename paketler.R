# Projenin kullandığı paketlerden eksik olanları kurar. Bir kere çalıştırman yeterli.

paketler <- c("tidyverse", "corrplot", "car", "lmtest", "sandwich", "leaps", "ggrepel")

eksik <- setdiff(paketler, rownames(installed.packages()))
if (length(eksik) > 0) install.packages(eksik) else message("Bütün paketler kurulu.")
