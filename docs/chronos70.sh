#!/usr/bin/env bash
# Chronos 70 pour Termux. Le modèle reste dans le dossier privé de Termux.
set -eu
umask 077
if ! command -v llama-server >/dev/null || ! command -v curl >/dev/null || ! command -v sha256sum >/dev/null; then
    if ! command -v pkg >/dev/null; then
        echo 'Installe llama-server, curl et sha256sum, puis relance ce fichier.' >&2
        exit 1
    fi
    pkg install -y llama-cpp curl coreutils
fi
rep="$HOME/.local/share/chronos70"
mkdir -p "$rep"
cd "$rep"
fichier=qwen2.5-coder-3b-instruct-q4_k_m.gguf
source="https://huggingface.co/Qwen/Qwen2.5-Coder-3B-Instruct-GGUF/resolve/main/$fichier"
somme=724fb256bec1ff062b2f65e4569e871ad2e95ab2a3989723d1769c54294730b7
verifier() {
    printf '%s  %s\n' "$somme" "$1" | sha256sum -c -
}
if [ ! -e "$fichier" ]; then
    printf '%s\n' "Téléchargement de Qwen2.5 Coder 3B (2,1 Go). En cas de coupure, relance ce script."
    if [ ! -f "$fichier.part" ] || [ "$(wc -c < "$fichier.part")" -lt 2104932800 ]; then
        curl --fail --location --proto '=https' --proto-redir '=https' --retry 3 --continue-at - --output "$fichier.part" "$source"
    fi
    if ! verifier "$fichier.part"; then
        mv -n "$fichier.part" "$fichier.invalide-$(date +%s)"
        echo 'Téléchargement invalide, fichier isolé. Relance le script.' >&2
        exit 1
    fi
    mv -n "$fichier.part" "$fichier"
else
    verifier "$fichier" || { echo "Modèle invalide. Conserve-le sous un autre nom et relance le script." >&2; exit 1; }
fi
printf '%s\n' "Chargement de Chronos sur cet appareil (127.0.0.1:18770)." "Garde Termux ouvert. Ctrl+C pour arrêter le modèle."
options=()
aide="$(llama-server --help 2>&1)"
if [[ "$aide" == *"--cors-origins"* ]]; then options+=(--cors-origins localhost); fi
if [[ "$aide" == *"--cache-ram"* ]]; then options+=(--cache-ram 0); fi
if [[ "$aide" == *"--no-webui"* ]]; then options+=(--no-webui); fi
if [[ "$aide" == *"--log-verbosity"* ]]; then options+=(--log-verbosity 2); fi
exec llama-server -m "$rep/$fichier" --host 127.0.0.1 --port 18770 -c 8192 -t 3 -np 1 "${options[@]}"
