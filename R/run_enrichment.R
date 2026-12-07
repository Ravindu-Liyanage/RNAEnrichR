#' Run GO and KEGG over-representation analysis
#'
#' @param genes Character vector of gene SYMBOLs (the DEGs).
#' @param universe Optional character vector of background gene SYMBOLs
#'   (all tested genes). Recommended.
#' @param ont GO ontology: "BP", "MF", "CC" or "ALL".
#' @param pvalue_cutoff Adjusted p-value cutoff.
#' @return A list with elements `go` and `kegg` (enrichResult objects).
#' @export
run_enrichment <- function(genes, universe = NULL, ont = "BP",
                           pvalue_cutoff = 0.05) {
  orgdb <- org.Hs.eg.db::org.Hs.eg.db
  genes <- unique(stats::na.omit(genes))
  if (!is.null(universe)) universe <- unique(stats::na.omit(universe))

  go <- clusterProfiler::enrichGO(
    gene = genes, universe = universe, OrgDb = orgdb,
    keyType = "SYMBOL", ont = ont, pAdjustMethod = "BH",
    pvalueCutoff = pvalue_cutoff
  )

  gene_ids <- clusterProfiler::bitr(genes, fromType = "SYMBOL",
                                    toType = "ENTREZID", OrgDb = orgdb)
  univ_ids <- NULL
  if (!is.null(universe)) {
    univ_ids <- clusterProfiler::bitr(universe, fromType = "SYMBOL",
                                      toType = "ENTREZID",
                                      OrgDb = orgdb)$ENTREZID
  }
  kegg <- clusterProfiler::enrichKEGG(
    gene = unique(gene_ids$ENTREZID), universe = univ_ids,
    organism = "hsa", pvalueCutoff = pvalue_cutoff
  )
  kegg <- clusterProfiler::setReadable(kegg, OrgDb = orgdb, keyType = "ENTREZID")

  list(go = go, kegg = kegg)
}
