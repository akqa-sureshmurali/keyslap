"""Write native copies for the new SVGs. Never overwrite a saved design without --replace."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import subprocess,json,sys

def convert(svg):
    native=svg.with_suffix(".vectorcraft")
    if native.exists() and "--replace" not in sys.argv:
        return False
    job=subprocess.run(["vectorcraft-cli","--safe-mode","convert",str(svg),str(native)], capture_output=True,text=True,check=True)
    response=json.loads(job.stdout)
    if response.get("warnings") or response.get("importWarnings"):
        print(svg,response)
    assert native.stat().st_size>600
    return True

with ThreadPoolExecutor(max_workers=3) as pool:
    print("VectorCraft files exported", sum(pool.map(convert,sorted(Path("assets").glob("*/*.svg")))))
