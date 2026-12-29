"""Comparer localement deux exports Alina consécutifs, sans copier leurs données privées."""
from argparse import ArgumentParser
from collections import Counter
import json
from pathlib import Path

ACTIONS = ("garde", "assaut", "trajet", "repli", "veille")


def lire(path):
    data = json.loads(path.read_text(encoding="utf-8-sig"))
    net = data["cerveau121c"]["reseau"]
    return data["incidents"], net, int(data["memoire"]["nombre"])


def mesures(combats):
    resultat = {}
    for c in combats:
        direct = c.get("releve121e", {}).get("direct121e", {})
        if "apprentissages" not in direct:
            continue
        numero = int(c["combat"])
        ms = c["bilan"]["ms"]
        if numero in resultat or direct["combat"] != numero or ms <= 0 or ms != c["releve121e"]["ms"]:
            raise ValueError(f"Vérifier la durée et les identifiants du combat {numero}")
        resultat[numero] = (int(direct["apprentissages"]), int(ms))
    return resultat


def rythme(groupe):
    if not groupe:
        raise ValueError("Aucun combat terminé avec télémétrie directe")
    nombre = sum(n for n, _ in groupe.values())
    ms = sum(t for _, t in groupe.values())
    taux = 60000 * nombre / ms
    print(f"Combats {min(groupe)} à {max(groupe)} ({len(groupe)} mesurés) • "
          f"{nombre} résultats en {ms/1000:.3f} s • {taux:.2f}/min")
    return nombre, taux


def interruptions(incidents):
    return sum(c.get("releve121e", {}).get("direct121e", {}).get("apprentissages", 0)
               for c in incidents["interruptions"])


def comparer(avant, apres):
    i0, r0, n0 = lire(avant)
    i1, r1, n1 = lire(apres)
    a, b = r0["memoire"], r1["memoire"]
    if n1 <= n0 or not a or b[:len(a)] != a:
        raise ValueError("Historique différent ou mémoire tronquée. Vérifier les exports.")
    ancien = mesures(i0["combats"])
    recents = mesures(i1["combats"])
    if any(recents.get(k) != valeur for k, valeur in ancien.items()):
        raise ValueError("Les combats de référence diffèrent.")
    _, taux0 = rythme(ancien)
    ajouts = {k: v for k, v in recents.items() if n0 < k <= n1}
    if len(ajouts) != n1 - n0:
        raise ValueError("Télémétrie partielle dans la deuxième série")
    total, taux1 = rythme(ajouts)
    if taux0:
        print(f"Rapport des fréquences • {taux1/taux0:.2f}")
    ecart = interruptions(i1) - interruptions(i0)
    print(f"Mémoire • {len(a)} → {len(b)} • combats terminés +{total} • interruptions {ecart:+}")
    if len(b) - len(a) != total + ecart:
        print("Écart à examiner entre mémoire et journaux")
    comptes = Counter()
    for x, echec in b[len(a):]:
        if len(x) != 13 or x[:5].count(1) != 1 or echec not in (0, 1):
            raise ValueError("Encodage de la mémoire différent de la 121j")
        comptes[ACTIONS[x[:5].index(1)], int(echec)] += 1
    for action in ACTIONS:
        ok, ko = comptes[action, 0], comptes[action, 1]
        print(f"{action} • {ok+ko} observations • {ok} réussites • {ko} échecs")
    for r in (r0, r1):
        print("Reprises du repli de Rex •", int(r["escouade_rex121b"].get("back", {}).get("emplois", 0)))
    print("Fréquence de retours locaux, toutes menaces confondues. Aucune attribution au char seul.")


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("avant", type=Path)
    parser.add_argument("apres", type=Path)
    args = parser.parse_args()
    comparer(args.avant, args.apres)
