#' Export enrichment results to Excel
#'
#' @param res List returned by `run_enrichment()`.
#' @param file Output .xlsx path.
#' @return The file path, invisibly.
#' @export
export_enrichment <- function(res, file = "enrichment_results.xlsx") {
  sheets <- list(
    GO   = as.data.frame(res$go),
    KEGG = as.data.frame(res$kegg)
  )
  openxlsx::write.xlsx(sheets, file = file)
  invisible(file)
}
