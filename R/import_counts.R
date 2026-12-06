# Load and check the data
counts_file = "C:/Users/sands/OneDrive/Documents/Bioinformatics/Software_developmen_course/Seminar/E-MTAB-2523.counts.txt"
counts =read.table(counts_file, header =TRUE, sep = "\t", check.names = FALSE )
head(counts[, 1:4])
sample_table = read.table(sample_file, header = TRUE, sep = "\t", check.names = FALSE)

head(sample_table[, 1:4])

# Match count columns to samples
count_samples =colnames(counts)[-1]
head(count_samples)

# Create DGEList object
count_matrix = as.matrix(counts[, -1])
edg_data = edgeR::DGEList(counts = count_matrix,
                          genes = counts ["Gene"],
                          group =sample_table$disease)

# Filter
keep = edgeR::filterByExpr(edg_data)
table(keep)

data_filter = edg_data[keep, , keep.lib.sizes =FALSE]
nrow(data_filter)

# Normalize samples
data_filter = edgeR::normLibSizes(data_filter, method = "TMM")

# View the library sizes and normalization factors
data_filter$samples

# Check the patient pairing
with(sample_table, table(individual, disease))

sample_table$individual = factor(sample_table$individual)
sample_table$disease = factor(sample_table$disease, levels = c("normal", "carcinoma"))

design = model.matrix(~ individual + disease, data = sample_table)
colnames(design)

# Estimate gene dispersion
data_filter = edgeR::estimateDisp(data_filter, design)

# Fit the model for each gene
fit = edgeR::glmQLFit(data_filter, design)

# Test carcinoma versus normal, accounting for the patient
test = edgeR::glmQLFTest(fit, coef = "diseasecarcinoma")

# View the 10 top-ranked genes
edgeR::topTags(test, n = 10)

# Extract and Filter Significant Genes (DEGs)
all_results = edgeR::topTags(test, n = Inf)$table
degs = subset(all_results, FDR < 0.05 & abs (logFC) >= 1)
nrow(degs)           #Total DEGs
sum(degs$logFC > 0)  #Higher in carcinoma
sum(degs$logFC < 0)  #Lower in carcinoma

# Export the results to Excel
output_file = "E-MTAB-2523_edgeR_results.xlsx"

openxlsx::write.xlsx(
  list(DEGs = degs, All_tested = all_results),
  file = output_file,
  rowNames = FALSE
)

normalizePath(output_file)

