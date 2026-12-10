# RNAEnrichR 0.1.0 (2026-12-10)

First release of RNAEnrichR, an R package for differential expression and enrichment analysis of RNA-seq count data. It was developed by Sarah AL-Qerbi and Ravindu Liyanage.

## New features

* `import_counts()` imports an RNA-seq count table and the matching sample information into R.
* `filter_normalize()` removes low-expressed genes and normalizes the counts.
* `run_differential_expression()` identifies differentially expressed genes between conditions (carcinoma vs normal) with edgeR, filtered on FDR and log2 fold change.
* `export_results()` writes the differential expression results to an Excel file using openxlsx.
* `run_enrichment()` performs Gene Ontology (GO) and KEGG over-representation analysis with clusterProfiler. Gene symbols are converted to Entrez IDs for KEGG, and enrichplot dot plots are produced.
* `export_enrichment()` writes the GO and KEGG enrichment results to Excel.

## Documentation

* Added help pages for all exported functions, written with roxygen2.
* Added a user manual vignette that walks through the full workflow on the E-MTAB-2523 colorectal carcinoma dataset.
* Added a README with an overview, installation instructions and a usage example.

## Package infrastructure

* Added unit tests with testthat.
* Added a small example dataset in `data/`.
* Added an MIT license.
