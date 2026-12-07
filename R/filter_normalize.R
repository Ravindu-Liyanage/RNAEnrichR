#' Filter low-expression genes and normalize RNA-seq libraries
#'
#' @param counts Counts table from import_counts(), with gene identifiers
#'   in the first column and one count column per sample.
#' @param sample_table Sample table from import_counts(), with columns
#'   named sample and disease.
#' @return An edgeR DGEList containing the retained genes, their raw
#'   counts and one TMM normalization factor per sample.
#' @export
filter_normalize = function(counts, sample_table) {
  if (!"disease" %in% names(sample_table)) {
    stop("The sample table needs a column named 'disease'.")
  }

  if (!identical(colnames(counts)[-1], as.character(sample_table$sample))) {
    stop("The sample IDs must match the count columns in the same order.")
  }

  # Create the edgeR object
  count_matrix = as.matrix(counts[, -1, drop = FALSE])
  edg_data = edgeR::DGEList(
    counts = count_matrix,
    genes = counts[1],
    group = sample_table$disease
  )

  # Keep genes with enough counts and recalculate library sizes
  keep = edgeR::filterByExpr(edg_data)
  data_filter = edg_data[keep, , keep.lib.sizes = FALSE]

  # Calculate one TMM factor per sample
  data_filter = edgeR::normLibSizes(data_filter, method = "TMM")
  return(data_filter)
}
