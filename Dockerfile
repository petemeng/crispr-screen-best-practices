# ==============================================================================
# Dockerfile — CRISPR Screen Best Practices
# Full reproducibility container for the MAGeCK analysis pipeline
# ==============================================================================

FROM condaforge/mambaforge:latest

# ---------- Metadata labels ----------
LABEL title="CRISPR Screen Best Practices"
LABEL description="A complete 6-chapter CRISPR screen analysis tutorial using MAGeCK, from FASTQ to publication figures."
LABEL author="CRISPR-BindePot"
LABEL version="1.0"
LABEL org.opencontainers.image.source="https://github.com/crispr-bindepot/crispr-screen-best-practices"

# ---------- System dependencies ----------
RUN apt-get update && apt-get install -y --no-install-recommends \
        make \
        wget \
        curl \
        ca-certificates \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# ---------- Set working directory ----------
WORKDIR /app

# ---------- Install conda environment ----------
COPY environment.yml .
RUN mamba env create -f environment.yml \
    && mamba clean --all --yes

# ---------- Copy all project files ----------
COPY . .

# ---------- Activate environment on entry ----------
# Make RUN commands use the conda environment
SHELL ["conda", "run", "-n", "crispr-screen-bindery", "/bin/bash", "-c"]

# Ensure the environment is activated for interactive use
ENTRYPOINT ["conda", "run", "--no-capture-output", "-n", "crispr-screen-bindery"]

# ---------- Default command ----------
CMD ["make", "all"]
