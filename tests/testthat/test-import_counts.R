make_files <- function(sample_ids = c("s1", "s2", "s3"),
                       count_cols = c("s1", "s2", "s3")) {
  counts_file <- tempfile(fileext = ".txt")
  sample_file <- tempfile(fileext = ".txt")

  counts <- data.frame(gene = c("TP53", "MYC"),
                       matrix(c(10, 20, 30, 40, 50, 60), nrow = 2))
  colnames(counts) <- c("gene", count_cols)
  utils::write.table(counts, counts_file, sep = "\t", quote = FALSE, row.names = FALSE)

  samples <- data.frame(sample = sample_ids,
                        condition = c("normal", "carcinoma", "carcinoma"))
  utils::write.table(samples, sample_file, sep = "\t", quote = FALSE, row.names = FALSE)

  list(counts = counts_file, samples = sample_file)
}

test_that("import_counts returns a list with counts and sample_table", {
  f <- make_files()
  out <- import_counts(f$counts, f$samples)
  expect_type(out, "list")
  expect_named(out, c("counts", "sample_table"))
  expect_equal(nrow(out$counts), 2)
  expect_equal(ncol(out$counts), 4)
  expect_equal(nrow(out$sample_table), 3)
})

test_that("import_counts errors when the sample column is missing", {
  f <- make_files()
  bad <- utils::read.delim(f$samples)
  names(bad)[1] <- "id"
  utils::write.table(bad, f$samples, sep = "\t", quote = FALSE, row.names = FALSE)
  expect_error(import_counts(f$counts, f$samples), "column named 'sample'")
})

test_that("import_counts errors when sample IDs do not match count columns", {
  f <- make_files(sample_ids = c("s1", "s3", "s2"))
  expect_error(import_counts(f$counts, f$samples), "same order")
})

test_that("import_counts errors on a missing file", {
  expect_error(import_counts("nope.txt", "nope2.txt"))
})
