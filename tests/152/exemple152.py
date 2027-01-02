from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"148"))
from exemple import projet as base

def projet(revision=0):
    p=base(revision)
    p["operation"]=[[11,-30,90,6,240,1,revision%4],[0,14,22,2],[4,-9,24,1],[-5,-21,18,2],[0,-30,25,0],[12,21,24,18,26,32,9]]
    p["operation"]+=[list(map(int,r)) for r in ["310010015","001212100","400111004","030010050","002111200","010010010","010020010","510111013"]]
    return p
