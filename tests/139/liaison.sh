#!/usr/bin/env bash
# Modèle HTTP simulé. Le jeu et les relais fonctionnent sur des profils temporaires.
set -euo pipefail
pilote=$(realpath "$(dirname "$0")/../137a/liaison.py")
projet=$(realpath "${1:?Indiquer la copie 139 importée}")
for action in --stop --suspendre --relance; do
  python3 "$pilote" "$projet" --ecole --trois --relais139 "$action"
done
python3 "$pilote" "$projet" --ecole --trois --relance
python3 "$pilote" "$projet" --ecole --relance
