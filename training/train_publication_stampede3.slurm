#!/bin/bash
#SBATCH -J mace_pub
#SBATCH -o mace_pub.%j.out
#SBATCH -p <PARTITION>
#SBATCH -N 1
#SBATCH -n 1
#SBATCH -c 112
#SBATCH -t 48:00:00
#SBATCH -A <TACC_ALLOCATION>

set -euo pipefail

module purge
module load python
source <PATH_TO_MACE_ENV>/bin/activate

export OMP_NUM_THREADS=${SLURM_CPUS_PER_TASK:-112}
SEED=${SEED:-42}
MODEL_NAME="mace_publication_seed${SEED}"

mkdir -p run_metadata
{
  date
  python --version
  python -c "import mace; print('MACE version:', mace.__version__)"
  python -m pip freeze
} > "run_metadata/${MODEL_NAME}_environment.txt"

git rev-parse HEAD > "run_metadata/${MODEL_NAME}_git_commit.txt" 2>/dev/null || true

srun mace_run_train \
  --name "${MODEL_NAME}" \
  --train_file train.xyz \
  --valid_file val.xyz \
  --energy_key REF_energy \
  --forces_key REF_forces \
  --model MACE \
  --r_max 6.0 \
  --hidden_irreps '128x0e + 128x1o' \
  --num_interactions 2 \
  --correlation 3 \
  --max_ell 3 \
  --num_radial_basis 8 \
  --scaling rms_forces_scaling \
  --E0s average \
  --loss weighted \
  --energy_weight 1.0 \
  --forces_weight 10.0 \
  --batch_size 8 \
  --valid_batch_size 8 \
  --max_num_epochs 2000 \
  --lr 0.005 \
  --weight_decay 1e-8 \
  --scheduler ReduceLROnPlateau \
  --scheduler_patience 10 \
  --lr_factor 0.8 \
  --patience 200 \
  --eval_interval 5 \
  --stage_two \
  --start_stage_two 1600 \
  --ema \
  --ema_decay 0.99 \
  --amsgrad \
  --clip_grad 10.0 \
  --default_dtype float64 \
  --error_table PerAtomRMSE \
  --device cpu \
  --seed "${SEED}" \
  --restart_latest \
  --keep_checkpoints \
  --save_cpu \
  --results_dir "results/${MODEL_NAME}" \
  --checkpoints_dir "checkpoints/${MODEL_NAME}" \
  --model_dir "models/${MODEL_NAME}" \
  --log_dir "logs/${MODEL_NAME}"
