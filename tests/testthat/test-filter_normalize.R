make_input <- function(disease = rep(c("normal", "carcinoma"), each = 3),
                       sample_ids = paste0("s", 1:6)) {
  mat <- rbind(
    FILLER = rep(5000, 6),
    HIGH_A = c(200, 220, 210, 400, 420, 390),
    HIGH_B = c(150, 160, 155, 80, 90, 85),
    LOW    = c(1, 0, 1, 0, 0, 1),
    ZERO   = rep(0, 6)
  )
  colnames(mat) <- paste0("s", 1:6)

  counts <- data.frame(gene = rownames(mat), mat, row.names = NULL, check.names = FALSE)
  sample_table <- data.frame(sample = sample_ids, disease = disease)
  list(counts = counts, sample_table = sample_table)
}

test_that("filter_normalize returns an edgeR DGEList", {
  x <- make_input()
  out <- filter_normalize(x$counts, x$sample_table)
  expect_s4_class(out, "DGEList")
  expect_equal(nrow(out$samples), 6)
  expect_equal(as.character(out$samples$group), x$sample_table$disease)
})

test_that("filter_normalize removes low-expressed genes and keeps expressed ones", {
  x <- make_input()
  out <- filter_normalize(x$counts, x$sample_table)
  kept <- out$genes[[1]]
  expect_false("ZERO" %in% kept)
  expect_false("LOW" %in% kept)
  expect_true(all(c("FILLER", "HIGH_A", "HIGH_B") %in% kept))
  expect_lt(nrow(out), nrow(x$counts))
})

test_that("filter_normalize keeps raw counts unchanged for retained genes", {
  x <- make_input()
  out <- filter_normalize(x$counts, x$sample_table)
  expected <- as.matrix(x$counts[x$counts$gene %in% out$genes[[1]], -1])
  expect_equal(unname(out$counts), unname(expected))
})

test_that("filter_normalize gives one positive TMM factor per sample", {
  x <- make_input()
  out <- filter_normalize(x$counts, x$sample_table)
  expect_length(out$samples$norm.factors, 6)
  expect_true(all(out$samples$norm.factors > 0))
})

test_that("filter_normalize recalculates library sizes after filtering", {
  x <- make_input()
  out <- filter_normalize(x$counts, x$sample_table)
  expect_equal(unname(out$samples$lib.size), unname(colSums(out$counts)))
})

test_that("filter_normalize errors when the disease column is missing", {
  x <- make_input()
  names(x$sample_table)[names(x$sample_table) == "disease"] <- "condition"
  expect_error(filter_normalize(x$counts, x$sample_table), "column named 'disease'")
})

test_that("filter_normalize errors when sample IDs do not match count columns", {
  x <- make_input(sample_ids = paste0("s", c(1, 2, 3, 4, 6, 5)))
  expect_error(filter_normalize(x$counts, x$sample_table), "same order")
})
