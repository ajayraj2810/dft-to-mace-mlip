#!/usr/bin/env bash
set -euo pipefail

for seed in 42 123 2026; do
  sbatch --export=ALL,SEED="${seed}" training/train_publication_stampede3.slurm
done
