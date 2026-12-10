# RNAEnrichR

RNAEnrichR is an R package for RNA-seq differential expression and enrichment analysis. It takes a count table and a sample table through a short workflow:

1. Import the data and filter out low-expressed genes.
2. Normalize the counts and find differentially expressed genes (DEGs) with edgeR.
3. Run Gene Ontology (GO) and KEGG over-representation analysis with clusterProfiler.
4. Visualize the results with enrichplot.
5. Export the DEG and enrichment tables to Excel.

The package was developed as a mini-project in the course BI503G (Autumn 2026). The case study is the E-MTAB-2523 dataset, which has colorectal carcinoma and normal tissue samples.

## Installation

Install the Bioconductor dependencies first, then the package from GitHub:

```r
install.packages(c("BiocManager", "devtools"))
BiocManager::install(c("edgeR", "clusterProfiler", "enrichplot", "org.Hs.eg.db"))
install.packages("openxlsx")

devtools::install_github("Ravindu-Liyanage/RNAEnrichR")
```

## Quick start

The example files are in the `data/` folder of this repository. Clone the repository and run the code from its main folder:

```r
library(RNAEnrichR)

inputs      <- import_counts("data/your_counts.txt", "data/your_samples.txt")
data_filter <- filter_normalize(inputs$counts, inputs$sample_table)
results     <- run_differential_expression(data_filter, inputs$sample_table,
                                           fdr_cutoff = 0.05, logfc_cutoff = 1)
export_results(results, "edgeR_results.xlsx")

res <- run_enrichment(genes    = results$DEGs$Gene,
                      universe = results$All_tested$Gene)
enrichplot::dotplot(res$go, showCategory = 15)
export_enrichment(res, "enrichment_results.xlsx")
```

KEGG analysis needs an internet connection. A warning that some gene symbols could not be mapped to Entrez IDs is expected.

## Functions

| Function | Purpose |
|---|---|
| `import_counts()` | Read the count table and sample table and check that the sample IDs match |
| `filter_normalize()` | Remove low-expressed genes and apply TMM normalization (edgeR) |
| `run_differential_expression()` | Find DEGs, filtered on FDR and log2 fold change |
| `export_results()` | Write the DEG results to Excel |
| `run_enrichment()` | GO and KEGG over-representation analysis |
| `export_enrichment()` | Write the enrichment results to Excel |

## Documentation

- **User manual:** `vignettes/RNAEnrichR_user_manual.html` is a step-by-step walkthrough of the E-MTAB-2523 case study. Download it from this repository and open it in a browser. The source is `vignettes/RNAEnrichR_user_manual.Rmd`.
- **Function help:** after loading the package, use `?import_counts`, `?run_enrichment` and so on.
- **Changes:** see `NEWS.md` for the version history.

#
## Example data

The `data/` folder holds the E-MTAB-2523 count table and sample table used in the case study. Running the quick start on them produces the edgeR results workbook. Its `DEGs` sheet has the 2,004 selected genes, and the `All_tested` sheet has all 14,133 tested genes, used as the background for enrichment. Result files are not stored in the repository, so run the workflow to create them.

## Authors

Sarah AL-Qerbi and Ravindu Liyanage

## License

MIT License. See `LICENSE`.
