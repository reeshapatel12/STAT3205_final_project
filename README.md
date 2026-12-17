# NOAA Storm Events Data and Analysis of Heat-Related Events

## Project Description
This project fksjf and sldkfj storm events data collected and reported by the National Oceanic and Atmospheric Administration (NOAA) to

## Steps to Reproduce the Project
**1. Clone the Repository**  
Navigate to the directory where you want to store the project, and clone the repository using `git clone https://github.com/reeshapatel12/STAT3205_final_project.git` in your terminal. Then, navigate into the cloned repository with `cd STAT3205_final_project`.

**2. Create a Virtual Environment**  
Run the command `python3 -m venv venv` to create a virtual environment for this project, and then activate it with `source venv/bin/activate`.

**3. Install the Required Packages**  
Install the Python packages required for this analysis using `pip install -r requirements.txt`.

**4. Download the Storm Events Data**  
Download the raw data files from the NOAA storm events database for the years 2010 to 2014 by running `python download.py`.

**5. Load and Process the Data**  
Run `jupyter nbconvert --to script process_data.ipynb` to convert the notebook that processes the raw data into a Python script. Then, run the script to process the data and create and load the database tables with `python process_data.py`

**6. Query the Database**  
Run `jupyter nbconvert --to script query_results.ipynb` to convert the notebook that runs the SQL queries and stores the results into a Python script. Then, run this script with `python query_results.py` to execute the queries and save the outputs. 

**7. Perform the Analysis**  
Run `jupyter nbconvert --to script analysis.ipynb` to convert the notebook that performs the main analysis on heat-related events into a Python script. Then, run this script with `python analysis.py` to create and save the analysis tables and figures.

**8. Render the Final Report**  
Render the report file to generate the final report as a PDF with `quarto render report.qmd`