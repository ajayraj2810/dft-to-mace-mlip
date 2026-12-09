# MACE training on Stampede3

Two training configurations are retained for different purposes.

## Historical model

`train_stampede3.slurm` reproduces the model associated with the performance values currently reported in this repository:

- cutoff: 5.0 Å
- hidden irreps: `64x0e + 64x1o`
- batch size: 8
- maximum epochs: 300
- learning rate: 0.005
- energy/force weights: 1/10
- stage-two/SWA start: epoch 150
- CPU training with 112 OpenMP threads

Do not use the historical script as the recommended publication protocol without a new validation study.

## Publication protocol

`train_publication_stampede3.slurm` is the recommended candidate production configuration for the current 698/85/92 temperature-stratified split:

- MACE 0.3.17
- cutoff: 6.0 Å
- hidden irreps: `128x0e + 128x1o`
- 2 interaction layers
- correlation order: 3
- maximum spherical-harmonic degree: 3
- 8 radial basis functions
- weighted loss with energy/force weights 1/10
- batch size: 8
- maximum epochs: 2000
- stage two from epoch 1600
- EMA + AMSGrad
- float64
- seeds 42, 123, and 2026

The production training job intentionally uses only `train.xyz` and `val.xyz`. The fixed `test.xyz` set is evaluated only after the protocol is frozen.

Run all three seeds with:

```bash
bash training/submit_publication_ensemble.sh
```

Install the pinned production MACE version with:

```bash
python -m pip install -r training/requirements_publication.txt
```

See `docs/publication_training_protocol.md` for the validation and reporting strategy.
