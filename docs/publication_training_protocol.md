# Publication-grade MACE training protocol

This protocol is intended for the existing temperature-stratified dataset of 698 training, 85 validation, and 92 independent test configurations.

## Recommended production model

| Setting | Value |
|---|---|
| MACE version | 0.3.17 |
| model | MACE |
| cutoff, `r_max` | 6.0 Å |
| hidden irreps | `128x0e + 128x1o` |
| interaction layers | 2 |
| correlation order | 3 |
| maximum spherical-harmonic degree | 3 |
| radial basis functions | 8 |
| scaling | `rms_forces_scaling` |
| atomic reference energies | `average` |
| loss | `weighted` |
| energy weight | 1.0 |
| force weight | 10.0 |
| batch size | 8 |
| validation batch size | 8 |
| maximum epochs | 2000 |
| learning rate | 0.005 |
| weight decay | 1e-8 |
| scheduler | ReduceLROnPlateau |
| scheduler patience | 10 |
| learning-rate factor | 0.8 |
| early-stopping patience | 200 |
| evaluation interval | 5 epochs |
| stage two | enabled |
| stage-two start | epoch 1600 |
| EMA | enabled |
| EMA decay | 0.99 |
| AMSGrad | enabled |
| gradient clipping | 10.0 |
| precision | float64 |
| independent seeds | 42, 123, 2026 |

The training files use `REF_energy` and `REF_forces`, matching the Quantum ESPRESSO parsing workflow in this repository. The production training job does not pass `test.xyz` to MACE; test evaluation is performed only after the training protocol is frozen.

## Why this is stronger than the original portfolio model

The original model used a 5 Å cutoff, `64x0e + 64x1o`, and 300 epochs. That setup is retained for reproducibility of the currently reported test errors. The production protocol increases the cutoff and model capacity, explicitly fixes architectural parameters, uses current MACE stage-two terminology, applies EMA and AMSGrad, trains substantially longer with early stopping, and repeats training from three independent random seeds.

A 6 Å cutoff is the recommended candidate for this production run, not a value to assume without validation. For the manuscript, compare 5 and 6 Å using training/validation data only and retain the cutoff selected by validation performance and MD stability. Two interaction layers provide a 12 Å message-passing receptive field for a 6 Å direct cutoff.

## Publication workflow

1. Keep the current temperature-stratified train/validation/test split fixed.
2. Tune hyperparameters using only training and validation data.
3. Train three independent models with seeds 42, 123, and 2026.
4. Select the final protocol before examining test-set performance.
5. Evaluate every seed on the same untouched test set.
6. Report the mean and standard deviation across seeds for energy and force errors.
7. Report per-temperature test errors, not only the pooled test error.
8. Validate the MLIP in molecular dynamics, including energy stability and structural/dynamical observables relevant to the manuscript.
9. Archive the exact MACE version, random seed, environment, training log, and final model checksum for every reported model.

The SLURM script automatically records the Python/MACE environment and repository commit for each seed.

For a methods paper or a manuscript where the MLIP is central, also include a small cutoff/model-size sensitivity check, for example comparing 5 and 6 Å cutoffs while keeping the split unchanged.

## Running the ensemble

From the repository root:

```bash
bash training/submit_publication_ensemble.sh
```

For one model only:

```bash
sbatch --export=ALL,SEED=42 training/train_publication_stampede3.slurm
```

The test set should not be used to choose the architecture, cutoff, epoch count, or random seed.
