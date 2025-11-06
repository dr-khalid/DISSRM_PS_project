# DISSRM Project

## Overview
This project focuses on DISSRM (Dynamic Integrated System for Statistical Risk Management) analysis using a combination of Jupyter Notebooks and Stata.

## Project Structure
- `notebooks/`: Jupyter notebooks for data analysis and visualization
- `data/`: Data storage organized by processing stage
  - `raw/`: Original, unmodified data files
  - `processed/`: Cleaned and transformed data
  - `results/`: Analysis outputs and intermediate results
- `scripts/stata/`: Stata analysis scripts (.do files)
- `outputs/`: Final results and visualizations
  - `figures/`: Charts, plots, and visualizations
  - `tables/`: Summary tables and statistical outputs

## Tools Used
- **Jupyter Notebooks**: Data exploration, preprocessing, and visualization
- **Stata**: Statistical analysis and modeling
- **Python**: Data manipulation and analysis support
- **Git**: Version control

## Setup Instructions
1. Clone this repository
2. Install required Python packages: `pip install jupyter pandas numpy matplotlib seaborn`
3. Ensure Stata is properly installed and accessible
4. Open the project in VS Code with Jupyter and Stata extensions

## Usage
1. Start with data exploration in `notebooks/DISSRM_analysis.ipynb`
2. Run statistical analysis using Stata scripts in `scripts/stata/`
3. Generate final visualizations and reports in Jupyter notebooks

## Development Workflow
1. **Data Preparation**: Load and clean data using Jupyter/Python
2. **Statistical Analysis**: Perform statistical modeling in Stata
3. **Results & Visualization**: Create final outputs and visualizations

## Getting Started
Open `notebooks/DISSRM_analysis.ipynb` to begin the analysis workflow.

## Notes
- Keep data files organized by processing stage
- Document all analysis steps in notebooks
- Version control all code and documentation (exclude large data files)