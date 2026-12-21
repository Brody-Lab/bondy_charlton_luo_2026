#!/usr/bin/env bash

#SBATCH --job-name=17a_MMDDM
#SBATCH --array=1-126
#SBATCH --output=/mnt/cup/labs/brody/tzluo/analysis_data/analysis_2024_07_17a_MMDDM_uberphys/slurm.%A.%a.out
#SBATCH --error=/mnt/cup/labs/brody/tzluo/analysis_data/analysis_2024_07_17a_MMDDM_uberphys/slurm.%A.%a.err
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --partition Brody
#SBATCH --cpus-per-task 1
#SBATCH --mem=46750
#SBATCH --time=72:00:00
#SBATCH --mail-user=zhihaol@princeton.edu
#SBATCH --mail-type=all

analysisname="analysis_2024_07_17a_MMDDM_uberphys"
scriptsfolderpath="/usr/people/zhihaol/Documents/tzluo/analyses/${analysisname}/"
options_csv_path="${scriptsfolderpath}models.csv"
juliascript_path="${scriptsfolderpath}fit.jl"

module load julia/1.6.0
julia $juliascript_path $options_csv_path $SLURM_ARRAY_TASK_ID
