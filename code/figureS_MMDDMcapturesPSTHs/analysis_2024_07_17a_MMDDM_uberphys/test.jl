using FHMDDM
csvpath = "/mnt/cup/people/zhihaol/Documents/tzluo/analyses/analysis_2024_07_16b_MMDDM_uberphys/models.csv"
model = Model(csvpath, 6)
samplepaths = simulateandsave(model,1)
simulation = Model(samplepaths[1])


options = Options(csvpath,6)
trialsets = FHMDDM.loadtrialsets(options)
model = Model(options,trialsets)
save(options,trialsets)

using FHMDDM
csvpath = "/mnt/cup/people/zhihaol/Documents/tzluo/analyses/analysis_2024_07_16b_MMDDM_uberphys/models.csv"
options = Options(csvpath,6)
trialsets = FHMDDM.loadtrialsets(options)
save(options,trialsets)