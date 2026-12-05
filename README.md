# Acoustics of a movie theater: measurements vs. simulation

Room-acoustic study of the École Centrale de Lyon movie theater. Impulse responses measured in the room are compared with a geometrical-acoustics model in CATT-Acoustic, and the validated model is then used to test acoustic treatments.

![Reverberation time for source A0: simulation vs. measurement (mean ± std over receivers)](docs/img/rt-source-a0-sim-vs-exp.png)

| | |
|---|---|
| **Date** | November – December 2025 (measurements on 20 Nov, report on 5 Dec) |
| **Course** | MOD 1.6 Environmental Acoustics: Room Acoustics, Practical Work 1, École Centrale de Lyon (MSc in Acoustics) |
| **Type** | Practical work (pair) |
| **Authors** | Galileo Cofone Polack, Matias Salazar |
| **Teachers** | Maud Biscarat, Didier Dragna |

## Academic objective

Combine in-situ measurements and numerical simulation to characterise the room, in three steps:
1. **Model validation:** compare measured and simulated reverberation time T60, clarity C80, definition D50 and centre time ts, to judge the reliability of the CATT-Acoustic model.
2. **Spatial analysis:** check how homogeneous these parameters are over the audience area, using receiver positions and full parameter maps.
3. **Improvements:** use the model to explore acoustic treatments.

## What was done

- **Measurements.** Impulse responses were recorded with an impulsive source (clapper) and a Zoom recorder (24-bit, 96 kHz): 3 source positions (A0, A1, A2) × 9 receivers in the audience, plus a background-noise take.
- **Processing (MATLAB, own code).** For every impulse response the scripts compute octave-band T60, D50, C80, ts and SPL. Then they:
  - compare simulation and measurement per receiver and as mean ± standard deviation over the room;
  - compute the RMS error per parameter and band;
  - draw heat maps of each parameter over the seating area.
- **Simulation.** CATT-Acoustic model of the hall with the same source and receiver positions, exported per band and receiver.
- **Treatments.** Three wall and ceiling configurations were simulated: the original wood panels, plaster, and plaster plus a ceiling reflector. They were compared through SPL maps and the four parameters.

**Main findings.**
- The model reproduces the spectral and spatial trends, but gives systematically shorter reverberation times than measured. It is reliable for comparisons, less for absolute values.
- The audience area behaves as one acoustic volume with smooth front-to-back gradients.
- Plaster side walls plus a ceiling reflector even out the mid-frequency level towards the back rows, without hurting clarity.

| Original (wood), SPL at 1 kHz | Plaster + ceiling reflector, SPL at 1 kHz |
|---|---|
| ![](docs/img/spl-map-1khz-wood.png) | ![](docs/img/spl-map-1khz-plaster-reflector.png) |

The full analysis is in the report: [docs/report-en.pdf](docs/report-en.pdf).

## Repository layout

```
src/                     MATLAB scripts (own code)
  data_order.m           main script: loads everything, builds the comparisons and figures
  process_impulse_wav.m  T60, D50, C80, ts per octave band from one impulse response
  compute_octave_spl_from_wav.m, get_RT_matrix.m, get_param_sim_exp.m, rms_error_param.m
  load_*.m, leer_tabla_catt.m, findWavInFolder.m      loaders for measured and CATT data
  plot_*.m               per-receiver plots, band statistics, heat maps
data/
  impulse_responses/     35 measured impulse responses (ZOOMxxxx/ZOOMxxxx_Tr1.WAV)
  catt_simulations/      CATT-Acoustic exports (A0, A1, A2 and treatments)
docs/                    report and figures
```

## Running it

Open MATLAB in `src/` and run `data_order.m`. The data paths are relative to the repository. Requires the Signal Processing Toolbox.

## Private materials

Some material stays in a private companion repository (`movie-theater-acoustics-private`):

```
movie-theater-acoustics-private/
├── guia-y-postprocesado-catedra/   lab handout and the course's post-processing scripts
├── borradores/                     earlier report version and scratch scripts
├── zoom-hprj/                      Zoom recorder project files of each take
└── todas-las-figuras/              every figure produced during the analysis
```

The drafts, recorder files and figures can be requested by email: **gcofone@fi.uba.ar**. The course handout and scripts belong to the teachers and are not shared.

## About this repository

Claude (Anthropic's AI assistant) may appear in this repository's contributor list because it was used in 2026 to organize the files and prepare them for GitHub. The project work itself was done by the authors listed above.
