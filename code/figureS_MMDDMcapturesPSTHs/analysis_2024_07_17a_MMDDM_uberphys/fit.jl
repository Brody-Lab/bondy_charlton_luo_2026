using FHMDDM
csvpath = ARGS[1]
row = parse(Int, ARGS[2])
options = Options(csvpath,row)
println(options.datapath)
# create a composite containing the data, parameters, and hyperparameters
model = Model(csvpath, row)
# learn the parameters and some hyperparameters of the model
initializeparameters!(model)
analyzeandsave(false, "initialization", model)
learnparameters!(model; initialize=false)
# save the parameters of the model, as well as compute and save quantities that are useful for characterizing the model
analyzeandsave(false, "results", model)
# simulate data based on the learned parameters
samplepaths = simulateandsave(model,1)
simulation = Model(samplepaths[1])
# learn recovery parameters by fitting to simulated data
learnparameters!(simulation)
analyzeandsave(false, "recovery", simulation)
