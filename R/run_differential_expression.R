#' Test for differential expression between carcinoma and normal tissue
#'
#' @param data_filter Filtered and normalized edgeR object from filter_normalize().
#' @param sample_table Sample table with sample, individual and disease columns.
#' @param fdr_cutoff Select genes with FDR below this value.
#' @param logfc_cutoff Select genes with absolute log2 fold change at least this large.
#' @return A list with two tables: DEGs (selected genes) and All_tested (all genes tested).
#' @export
run_differential_expression = function(data_filter, sample_table,
                                       fdr_cutoff = 0.05, logfc_cutoff = 1) {
  # Check that each count column has the correct patient and disease label
  required_columns = c("sample", "individual", "disease")
  if (!all(required_columns %in% names(sample_table))) {
    stop("The sample table needs sample, individual and disease columns.")
  }
  if (!identical(colnames(data_filter$counts), as.character(sample_table$sample))) {
    stop("The sample IDs must match the count columns in the same order.")
  }

  # Set normal tissue as the reference and account for patient pairing
  sample_table$individual = factor(sample_table$individual)
  sample_table$disease = factor(sample_table$disease, levels = c("normal", "carcinoma"))
  if (anyNA(sample_table$individual) || anyNA(sample_table$disease)) {
    stop("Each sample needs a patient ID and a disease label of 'normal' or 'carcinoma'.")
  }
  design = stats::model.matrix(~ individual + disease, data = sample_table)

  # Fit the model and test carcinoma versus normal for each gene
  data_filter = edgeR::estimateDisp(data_filter, design)
  fit = edgeR::glmQLFit(data_filter, design)
  test = edgeR::glmQLFTest(fit, coef = "diseasecarcinoma")

  # Keep the full results and select genes that pass both agreed cutoffs
  all_results = edgeR::topTags(test, n = Inf)$table
  keep = all_results$FDR < fdr_cutoff & abs(all_results$logFC) >= logfc_cutoff
  degs = all_results[keep, , drop = FALSE]

  return(list(DEGs = degs, All_tested = all_results))
}
