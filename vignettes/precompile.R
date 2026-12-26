# The vignettes are computed beforehand: some of their models take minutes, and
# sites that show the source of a vignette, such as GitHub and rdrr.io, then
# show the results as well.
#
#   *.Rmd.orig   the vignettes; edit these files
#   *.Rmd        the same with results and figures (*.png); do not edit
#
# Install the package and run this script from its root folder, about 15 minutes:
#   Rscript vignettes/precompile.R           # all vignettes
#   Rscript vignettes/precompile.R theory    # one vignette
todo <- commandArgs(TRUE)
if (!length(todo)) todo <- c("lunarcast", "theory")
setwd("vignettes")
for (v in todo) {
  unlink(Sys.glob(paste0(v, "-*.png")))
  knitr::knit(paste0(v, ".Rmd.orig"), paste0(v, ".Rmd"), envir = new.env())
  x <- readLines(paste0(v, ".Rmd"))
  x <- sub("[ \t]+$", "", x)
  x <- append(x, c("", sprintf("<!-- %s.Rmd is generated from %s.Rmd.orig: edit that file and run precompile.R -->",
                              v, v)), after = which(x == "---")[2])
  writeLines(x, paste0(v, ".Rmd"))
}
