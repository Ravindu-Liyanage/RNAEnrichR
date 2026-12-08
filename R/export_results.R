#' Export differential expression results to Excel
#'
#' @param results The list returned by run_differential_expression(),
#'   containing the DEGs and All_tested tables.
#' @param output_file Path and filename for the Excel workbook.
#' @return The output file path, invisibly.
#' @export
export_results = function(results, output_file) {
  openxlsx::write.xlsx(
    results[c("DEGs", "All_tested")],
    file = output_file,
    rowNames = FALSE
  )

  invisible(output_file)
}
