# Run from the repository root: Rscript render_report.R
required <- c("rmarkdown", "knitr", "dplyr", "gtsummary", "ggplot2", "tidyr",
              "forcats", "tibble", "scales", "lubridate", "labelled", "gt", "glue")
missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) stop("Install required packages: ", paste(missing, collapse = ", "))
stopifnot(file.exists("R/schema.R"), file.exists("data/synthetic_registry.csv"))
root <- normalizePath(".")
dir.create("reports", showWarnings = FALSE)
rmarkdown::render("analysis/IHCA_Registry_Analysis.Rmd", knit_root_dir = root,
                  output_dir = file.path(root, "reports"), output_file = "IHCA_Synthetic_Report.html",
                  envir = new.env(parent = globalenv()))
