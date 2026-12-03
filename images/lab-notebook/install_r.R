repo <- "https://packagemanager.posit.co/cran/__linux__/bookworm/latest"
options(
  repos = c(CRAN = repo),
  HTTPUserAgent = sprintf("R/%s R (%s)", getRversion(),
                          paste(getRversion(), R.version["platform"], R.version["arch"], R.version["os"]))
)
pkgs <- c("IRkernel", "sparklyr", "dplyr", "dbplyr", "tidyr", "ggplot2", "httr2", "jsonlite", "scales")
install.packages(pkgs, Ncpus = parallel::detectCores())
missing <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) stop("Failed to install: ", paste(missing, collapse = ", "))
IRkernel::installspec(user = FALSE, name = "ir", displayname = "R")
cat("R packages installed:", paste(pkgs, collapse = ", "), "\n")
