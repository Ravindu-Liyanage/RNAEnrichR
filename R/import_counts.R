#' Import RNA-seq counts and sample information
#'
#' @param counts_file Path to a tab-separated file with gene identifiers
#'   in the first column and one count column per sample.
#' @param sample_file Path to a tab-separated sample table with a
#'   column named sample, in the same order as the count columns.
#' @return A list with two tables named counts and sample_table.
#' @export
import_counts = function(counts_file, sample_file) {
  counts = utils::read.delim(counts_file, check.names = FALSE)
  sample_table = utils::read.delim(sample_file, check.names = FALSE)

  if (!"sample" %in% names(sample_table)) {
    stop("The sample table needs a column named 'sample'.")
  }

  count_samples = colnames(counts)[-1]
  if (!identical(count_samples, as.character(sample_table$sample))) {
    stop("The sample IDs must match the count columns in the same order.")
  }

  return(list(counts = counts, sample_table = sample_table))
}
