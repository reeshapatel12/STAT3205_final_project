# download the data files
import urllib.request
from pathlib import Path
import re

url = "https://www.ncei.noaa.gov/pub/data/swdi/stormevents/csvfiles/"
years = [2010,2011,2012,2013,2014]
files = ["details", "fatalities", "locations"]

curr_dir = Path.cwd()
data_dir = curr_dir / "data"
data_dir.mkdir(parents=True, exist_ok=True)

raw_data = data_dir / "raw_data"
raw_data.mkdir(parents=True, exist_ok=True)

def main():
    with urllib.request.urlopen(url, timeout=30) as response:
        html = response.read().decode("utf-8", errors="replace")

    downloads = []
    for year in years:
        for file in files:
            pattern = rf"StormEvents_{file}-ftp_v1\.0_d{year}_c\d{{8}}\.csv\.gz"
            matches = re.findall(pattern, html)
            filename = matches[-1]
            save_path = raw_data / filename

            file_url = url+filename
            urllib.request.urlretrieve(file_url, save_path)
            downloads.append(filename)
            print(f"downloaded: {filename}")
            with open(data_dir / "files_downloaded.txt", "a") as f:
                f.write(f"{filename}\n")

if __name__ == "__main__":
    main()