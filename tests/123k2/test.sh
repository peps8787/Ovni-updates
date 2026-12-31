set -eu
d=$(mktemp -d)
cp -R "$1"/. "$d"
unzip -p correctifs/109-Chronos.zip payloads/ovni/Depart.gd.bin >"$d/Depart.gd"
cp tests/123k2/Installation.gd correctifs/123k-*.zip "$d/"
cd "$d"
echo config_version=5 >project.godot
mkdir -p .temple_modules/123i-embarquement-419edddc59bc
echo '{}' >.temple_modules/123i-embarquement-419edddc59bc/journal.json
sed -i 's/options.repli=-.05/options.repli=-.10/;s/options.trajet+=.22/options.trajet+=.25/;s/action=choisir120/action = choisir120/' ovni/Autonomie107.gd
HOME="$d" XDG_CACHE_HOME="$d" godot --headless --quit-after 12 -s Installation.gd >journal 2>&1
cat journal
grep -q VALIDÉ journal
