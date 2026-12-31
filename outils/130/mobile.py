from pathlib import Path
docs=Path(__file__).resolve().parents[2]/'docs'
base=(docs/'chronos70.sh').read_text()
model=(base.replace('qwen2.5-coder-3b','qwen2.5-0.5b').replace('Qwen2.5-Coder-3B-Instruct-GGUF/resolve/main','Qwen2.5-0.5B-Instruct-GGUF/resolve/9217f5db79a29953eb74d5343926648285ec7e67')
.replace('724fb256bec1ff062b2f65e4569e871ad2e95ab2a3989723d1769c54294730b7','74a4da8c9fdbcd15bd1f6d01d621410d31c6fc00986f5eb687824e7b93d7a9db')
.replace('2104932800','491400032').replace('Coder 3B (2,1 Go)','0.5B (491 Mo)').replace('-c 8192 -t 3','-c 2048 -b 128 -ub 64 -t 2'))
relay=(docs/'alina130e.sh').read_text().replace('chronos70.sh','chronos130h.sh').replace('Alina 130e','Alina 130h')
prefix="""#!/usr/bin/env bash
set -eu
umask 077
cd "$HOME"
if ! command -v llama-server >/dev/null || ! command -v python3 >/dev/null || ! command -v curl >/dev/null; then
    pkg install -y python llama-cpp curl coreutils
fi
cat > chronos130h.sh.part <<'MODELE130H'
"""
(docs/'alina130h.sh').write_text(prefix+model.rstrip()+"\nMODELE130H\nmv chronos130h.sh.part chronos130h.sh\n"+relay)
