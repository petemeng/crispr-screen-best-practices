# ==============================================================================
# CRISPR Screen Best Practices — Complete Analysis Pipeline
# ==============================================================================
# A reproducible Makefile for the 6-chapter CRISPR screen analysis tutorial
# using MAGeCK. Covers real data (Sanson et al. 2018) and simulated datasets.
#
# Usage:
#   make setup      # Create conda environment
#   make data       # Download real data + generate simulated data
#   make all        # Run the entire pipeline
#   make clean      # Remove results (keep directory structure)
#   make test       # Quick smoke test
# ==============================================================================

.PHONY: all setup data mageck-test mageck-mle crispri-test drug-mle analysis clean test

# ------------------------------------------------------------------------------
# Directories
# ------------------------------------------------------------------------------
RESULTS_DIR   := results
DATA_DIR      := data
ANALYSIS_DIR  := analysis
SCRIPTS_DIR   := scripts

# ------------------------------------------------------------------------------
# Input files
# ------------------------------------------------------------------------------
COUNT_TABLE       := $(RESULTS_DIR)/sanson_count.count.txt
CRISPRI_COUNT     := $(DATA_DIR)/crispri/count_table.txt
DRUG_COUNT        := $(DATA_DIR)/drug_screen/count_table.txt
DRUG_DESIGN       := $(DATA_DIR)/drug_screen/design_matrix.txt
DESIGN_MATRIX     := $(RESULTS_DIR)/design_matrix_simple.txt

# ------------------------------------------------------------------------------
# Output prefixes
# ------------------------------------------------------------------------------
MAGECK_TEST_PREFIX  := $(RESULTS_DIR)/mageck_test
MAGECK_MLE_PREFIX   := $(RESULTS_DIR)/mageck_mle
CRISPRI_TEST_PREFIX := $(RESULTS_DIR)/crispri_test
DRUG_MLE_PREFIX     := $(RESULTS_DIR)/drug_mle

# ==============================================================================
# Main targets
# ==============================================================================

## all: Run the entire pipeline (data → mageck → R analysis)
all: data mageck-test mageck-mle crispri-test drug-mle analysis
	@echo "=============================================="
	@echo "  Pipeline complete!"
	@echo "  Results are in: $(RESULTS_DIR)/"
	@echo "=============================================="

## setup: Create conda environment from environment.yml
setup:
	@echo ">>> Creating conda environment from environment.yml ..."
	conda env create -f environment.yml
	@echo ">>> Environment created. Activate with: conda activate crispr-screen-bindery"

# ==============================================================================
# Data acquisition
# ==============================================================================

## data: Download real data and generate simulated datasets
data:
	@echo ">>> Downloading real data and generating simulated datasets ..."
	@mkdir -p $(DATA_DIR)/raw $(DATA_DIR)/crispri $(DATA_DIR)/drug_screen
	bash $(SCRIPTS_DIR)/download_data.sh
	@echo ">>> Data preparation complete."

# ==============================================================================
# MAGeCK analyses (Chapters 1–5)
# ==============================================================================

## mageck-test: Ch1-2 — MAGeCK test on Sanson A375 Brunello screen
mageck-test: data
	@echo ">>> Running MAGeCK test (Sanson A375 Brunello) ..."
	@mkdir -p $(RESULTS_DIR)
	mageck test \
		-k $(COUNT_TABLE) \
		-t A375_RepA,A375_RepB,A375_RepC \
		-c pDNA \
		-n $(MAGECK_TEST_PREFIX)
	@echo ">>> MAGeCK test complete: $(MAGECK_TEST_PREFIX)"

## mageck-mle: Ch3 — MAGeCK MLE with design matrix
mageck-mle: data $(DESIGN_MATRIX)
	@echo ">>> Running MAGeCK MLE (design matrix) ..."
	@mkdir -p $(RESULTS_DIR)
	mageck mle \
		-k $(COUNT_TABLE) \
		-d $(DESIGN_MATRIX) \
		-n $(MAGECK_MLE_PREFIX) \
		--norm-method median \
		--permutation-round 10
	@echo ">>> MAGeCK MLE complete: $(MAGECK_MLE_PREFIX)"

## Create design matrix for MLE analysis
$(DESIGN_MATRIX):
	@echo ">>> Creating design matrix for MLE ..."
	@mkdir -p $(RESULTS_DIR)
	@printf 'Samples\tbaseline\ttreatment\n' > $(DESIGN_MATRIX)
	@printf 'pDNA\t1\t0\n' >> $(DESIGN_MATRIX)
	@printf 'A375_RepA\t1\t1\n' >> $(DESIGN_MATRIX)
	@printf 'A375_RepB\t1\t1\n' >> $(DESIGN_MATRIX)
	@printf 'A375_RepC\t1\t1\n' >> $(DESIGN_MATRIX)
	@echo ">>> Design matrix created: $(DESIGN_MATRIX)"

## crispri-test: Ch4 — MAGeCK test on CRISPRi data (alpha-median)
crispri-test: data
	@echo ">>> Running MAGeCK test on CRISPRi data ..."
	@mkdir -p $(RESULTS_DIR)
	mageck test \
		-k $(CRISPRI_COUNT) \
		-t T12_rep1,T12_rep2 \
		-c T0_rep1,T0_rep2 \
		--gene-lfc-method alphamedian \
		-n $(CRISPRI_TEST_PREFIX)
	@echo ">>> CRISPRi MAGeCK test complete: $(CRISPRI_TEST_PREFIX)"

## drug-mle: Ch5 — MAGeCK MLE on drug screen data
drug-mle: data
	@echo ">>> Running MAGeCK MLE on drug screen data ..."
	@mkdir -p $(RESULTS_DIR)
	mageck mle \
		-k $(DRUG_COUNT) \
		-d $(DRUG_DESIGN) \
		-n $(DRUG_MLE_PREFIX) \
		--norm-method median \
		--permutation-round 10
	@echo ">>> Drug screen MLE complete: $(DRUG_MLE_PREFIX)"

# ==============================================================================
# R analysis (Chapters 1–6)
# ==============================================================================

## analysis: Run all 6 R analysis scripts in order
analysis: mageck-test mageck-mle crispri-test drug-mle
	@echo ">>> Running R analysis scripts ..."
	@echo "  [1/6] MAGeCK basics ..."
	Rscript $(ANALYSIS_DIR)/01_mageck_basics.R
	@echo "  [2/6] MLE analysis ..."
	Rscript $(ANALYSIS_DIR)/02_mle_analysis.R
	@echo "  [3/6] MAGeCKFlute analysis ..."
	Rscript $(ANALYSIS_DIR)/03_mageckflute.R
	@echo "  [4/6] CRISPRi analysis ..."
	Rscript $(ANALYSIS_DIR)/04_crispri_analysis.R
	@echo "  [5/6] Drug interaction analysis ..."
	Rscript $(ANALYSIS_DIR)/05_drug_interaction.R
	@echo "  [6/6] Publication figures ..."
	Rscript $(ANALYSIS_DIR)/06_publication_figures.R
	@echo ">>> All R analyses complete."

# ==============================================================================
# Utilities
# ==============================================================================

## clean: Remove results contents but keep directory structure
clean:
	@echo ">>> Cleaning results ..."
	rm -f $(RESULTS_DIR)/*.txt $(RESULTS_DIR)/*.tsv $(RESULTS_DIR)/*.csv
	rm -f $(RESULTS_DIR)/*.log $(RESULTS_DIR)/*.pdf $(RESULTS_DIR)/*.png
	rm -f $(RESULTS_DIR)/*.R $(RESULTS_DIR)/*.Rdata $(RESULTS_DIR)/*.RDS
	rm -f $(RESULTS_DIR)/*.sgrna_summary.txt $(RESULTS_DIR)/*.gene_summary.txt
	rm -rf $(RESULTS_DIR)/figures
	@echo ">>> Clean complete. Directory structure preserved."

## test: Quick smoke test — check that key output files exist
test:
	@echo ">>> Running smoke test ..."
	@echo "  Checking MAGeCK test outputs ..."
	@test -f $(MAGECK_TEST_PREFIX).gene_summary.txt   || (echo "FAIL: mageck_test.gene_summary.txt missing" && exit 1)
	@test -f $(MAGECK_TEST_PREFIX).sgrna_summary.txt  || (echo "FAIL: mageck_test.sgrna_summary.txt missing" && exit 1)
	@echo "  Checking MAGeCK MLE outputs ..."
	@test -f $(MAGECK_MLE_PREFIX).gene_summary.txt    || (echo "FAIL: mageck_mle.gene_summary.txt missing" && exit 1)
	@echo "  Checking CRISPRi test outputs ..."
	@test -f $(CRISPRI_TEST_PREFIX).gene_summary.txt  || (echo "FAIL: crispri_test.gene_summary.txt missing" && exit 1)
	@echo "  Checking drug screen MLE outputs ..."
	@test -f $(DRUG_MLE_PREFIX).gene_summary.txt      || (echo "FAIL: drug_mle.gene_summary.txt missing" && exit 1)
	@echo "  Checking design matrix ..."
	@test -f $(DESIGN_MATRIX)                         || (echo "FAIL: design_matrix_simple.txt missing" && exit 1)
	@echo "=============================================="
	@echo "  All smoke tests PASSED!"
	@echo "=============================================="
