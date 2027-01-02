"""Jeu de données du banc, jamais embarqué dans la mise à jour."""
from pathlib import Path
import sys
ici=Path(__file__).resolve().parent
sys.path.insert(0,str(ici.parent/"140d"))
from diagnostic import charger,miroir

def projet(revision=0):
    return dict(nom=("Écume" if not revision else "Marée"),intention="Ouvrir deux passages entre les abris.",
        renfort=18+revision,groupes=[90+revision,140],
        vagues=[[[5,65,4,8,2,3],[-5,85,2,7,3,4]],[[0,90,3,9,3,2],[2,75,1,6,1,0]],[[-4,70,2,10,3,3],[6,80,2,9,0,2]]],
        abris=[[-8,2,3,2,2,1],[9+revision,7,3,3,3,2],[22,-8,4,1,2,0]],
        regles=[[0,1,0,1,0,-6+revision],[0,2,0,0,1,3],[1,0,1,2,2,4]])
