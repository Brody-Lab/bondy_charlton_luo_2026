# goal
Fit the minimally-modified drift-diffusion model (MMDDM) to 21 recording sessions from the UberPhys project

# procedure
Sessions were extracted from the [following list](https://github.com/Brody-Lab/UberPhys/blob/main/thomas/src/%2BUBT/sessions.csv)

```
"A324_2023_07_19a"
"A324_2023_07_20"
"A324_2023_07_21"
"A324_2023_07_22"
"A324_2023_07_23"
"A324_2023_07_24"
"A324_2023_07_25"
"A327_2023_08_31"
"A327_2023_09_01"
"A327_2023_09_02"
"A327_2023_09_03"
"A327_2023_09_04"
"A327_2023_09_08"
"C211_2023_12_14"
"C211_2023_12_17"
"C211_2023_12_18"
"C211_2023_12_19"
"C211_2023_12_30"
"C211_2023_12_31"
"C211_2024_01_01"
"C211_2024_01_02"
```

For each of the 21 sessions, the raw spike times were previously processed into spike trains aligned to the stereoclick on each trial using the `SpkTr` module ([script](/analyses/analysis_2024_07_16a_SpkTr/call_makedatasets.m)). The SpkTr setting used was `settings_2024_05_30`.

For each session, the model was fit to either simultaneously recorded neurons across the five frontal brain regions dmFC, mPFC, M1, dStr, and vStr, or separately to each region. Six separate models are there fit to each session. For each model, only a subset of all simultaneously recorded neurons (even for a given region) was included to learn model parameters. Included neurons must have an average firing rate > 2 hz. 

Moreover, neurons must pass a set of [standard inclusion spikesorting curation criteria](https://github.com/Brody-Lab/UberPhys/blob/5ea7dea58af21fff81ff10df90a912b1b8e01dba/src/%2Buberphys/apply_inclusion_criteria.m). For each neuron, I quantified how well an ideal observer could distinguish between left and right choices on the basis of spike counts 0-0.5 s after stimulus onset with the scalar metric area under that receiver operating characteristic (auROC). The metric $|auROC-0.5|$ quantifies how well the neuron signals the animal's upcoming choice. Neurons were sorted according to this metric, and the top 100 neurons were included in model fitting.

Models were fit using the FHMDDM repository ([master branch at commit b5c9268](https://github.com/Brody-Lab/FHMDDM/tree/b5c92683a35ae9ef1548128892b0a8efb43fdaa6)

After fitting the model, a sample was generated using the optimal parameters, and a new model was fit to the recovered data:
* [julia script to use the FHMDDM module](/analyses/analysis_2024_07_16b_MMDDM_uberphys/fit.jl)
* [bash script parallelize model fitting across nodes on the spock cluster](/analyses/analysis_2024_07_16b_MMDDM_uberphys/fit.sh)