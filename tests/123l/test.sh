# Argument : dossier des scripts 123i
set -eu
for nom in Temple Reprise; do
(
d=$(mktemp -d)
cp -R "$1"/. "$d"
unzip -p correctifs/109-Chronos.zip payloads/ovni/Depart.gd.bin >"$d/Depart.gd"
cp tests/123l/Installation.gd correctifs/123l-Canonnieres.zip "$d/"
cp "correctifs/123k-$nom.zip" "$d/ancien.zip"
cd "$d"
echo config_version=5 >project.godot
mkdir -p .temple_modules/123i-embarquement-419edddc59bc
echo '{}' >.temple_modules/123i-embarquement-419edddc59bc/journal.json
HOME="$d" XDG_CACHE_HOME="$d" godot --headless --quit-after 12 -s Installation.gd >journal 2>&1
cat journal
grep -q VALIDÉ journal
)
done
