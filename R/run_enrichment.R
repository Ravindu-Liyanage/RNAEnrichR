#' Run GO and KEGG over-representation analysis
#'
#' @param genes Character vector of gene SYMBOLs.
#' @param universe Optional character vector of background gene SYMBOLs.
#' @param pvalue_cutoff Adjusted p-value cutoff.
#' @return A list with elements `go` and `kegg` (enrichResult objects).
#' @export
run_enrichment <- function(genes, universe = NULL, pvalue_cutoff = 0.05) {
  go <- clusterProfiler::enrichGO(
    gene = genes, universe = universe,
    OrgDb = org.Hs.eg.db::org.Hs.eg.db, keyType = "SYMBOL",
    ont = "BP", pvalueCutoff = pvalue_cutoff
  )
  ids <- clusterProfiler::bitr(genes, fromType = "SYMBOL",
                               toType = "ENTREZID",
                               OrgDb = org.Hs.eg.db::org.Hs.eg.db)
  kegg <- clusterProfiler::enrichKEGG(gene = ids$ENTREZID,
                                      organism = "hsa",
                                      pvalueCutoff = pvalue_cutoff)
  list(go = go, kegg = kegg)
}
