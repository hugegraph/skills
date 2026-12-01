#!/usr/bin/env bash
set -euo pipefail

usage() {
  printf '用法　bash %s [--dry-run] <imagegen 技能目录> <报告输出目录>\n' "$0" >&2
  exit 2
}

dry_run=false
if [[ ${1:-} == --dry-run ]]; then
  dry_run=true
  shift
fi
[[ $# == 2 ]] || usage
[[ -f "$1/SKILL.md" ]] || usage
skill_up_version=0.16.0
codex_version=0.172.0
pillow_version=12.2.0
[[ $(skill-up --version) == "skill-up version $skill_up_version" ]] || {
  printf '请使用 skill-up %s\n' "$skill_up_version" >&2
  exit 1
}

eval_dir=$(cd "$(dirname "$0")" && pwd)
skill_source=$(cd "$1" && pwd -P)
if [[ -n $(find "$skill_source" -type l -print -quit) ]]; then
  printf '请提供不含内部符号链接的 imagegen 技能目录\n' >&2
  exit 1
fi
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
suite="$stage/suite"
skill="$suite/skills/imagegen"
mkdir -p "$suite/evals" "$suite/skills"
cp -R "$skill_source" "$skill"
cp -R "$eval_dir/cases" "$eval_dir/eval.yaml" "$eval_dir/check-gifs.py" "$suite/evals/"
mkdir -p "$skill/references"
cp "$eval_dir/../technical-visuals.md" "$skill/references/technical-visuals.md"
if ! grep -Fq 'references/technical-visuals.md' "$skill/SKILL.md"; then
  printf '\nFor technical change illustrations, follow [the technical illustration guide](references/technical-visuals.md).\n' >> "$skill/SKILL.md"
fi

fetch_diff() {
  local dest="$suite/evals/fixtures/$1/pr.diff"
  mkdir -p "$(dirname "$dest")"
  gh api -H 'Accept: application/vnd.github.diff' "repos/$2/compare/$3" > "$dest"
  grep -q '^diff --git ' "$dest"
}

fetch_diff toolchain-880 apache/hugegraph-toolchain \
  3aab9c9509450eca3986b6f075b9db4c0e24ded3...6df762683bfa3424ee41410e4a468fa7333793f4
fetch_diff server-3418 apache/hugegraph \
  96ce802a25672f8b7b0d08c49e68db694231f5e4...476e80d603e79bcc7611714243654e491ad30574

printf '{}\n' > "$stage/skill-up.yaml"
config="$suite/evals/eval.yaml"
skill-up --config "$stage/skill-up.yaml" validate "$config"
if [[ $dry_run == true ]]; then
  skill-up --config "$stage/skill-up.yaml" run "$config" --dry-run --output-dir "$2"
  exit
fi

[[ $(codex --version) == "codex-cli $codex_version" ]] || {
  printf '请使用 Codex CLI %s\n' "$codex_version" >&2
  exit 1
}
[[ $(python3 -c 'import PIL; print(PIL.__version__)') == "$pillow_version" ]] || {
  printf '请安装 Pillow %s\n' "$pillow_version" >&2
  exit 1
}
auth_file=${IMAGEGEN_CODEX_AUTH_FILE:-${CODEX_HOME:-$HOME/.codex}/auth.json}
[[ -r "$auth_file" ]] || {
  printf '请先登录 Codex 并通过 IMAGEGEN_CODEX_AUTH_FILE 指定可读的 auth.json\n' >&2
  exit 1
}

export CODEX_HOME="$stage/codex"
mkdir -m 700 "$CODEX_HOME"
install -m 600 "$auth_file" "$CODEX_HOME/auth.json"
unset OPENAI_API_KEY CODEX_API_KEY GH_TOKEN GITHUB_TOKEN
cat > "$CODEX_HOME/config.toml" <<'TOML'
approval_policy = "never"
cli_auth_credentials_store = "file"
web_search = "disabled"
allow_login_shell = false

[features]
image_generation = true
multi_agent_v2 = true
skip_host_skill_discovery = true

[agents]
enabled = true
TOML

python3 - "$suite" "$2" "$skill_up_version" "$codex_version" "$pillow_version" <<'PY'
from hashlib import sha256
import json
import os
from pathlib import Path
import sys

suite, report = map(Path, sys.argv[1:3])
report.mkdir(parents=True, exist_ok=True)
if any(report.iterdir()):
    sys.exit("请选择空的报告输出目录")

inputs = sorted(p for p in suite.rglob("*") if p.is_file())
manifest = {
    "versions": dict(zip(("skill-up", "codex", "Pillow"), sys.argv[3:])),
    "sha256": {p.relative_to(suite).as_posix(): sha256(p.read_bytes()).hexdigest() for p in inputs},
}
with (report / "inputs.json").open("x", encoding="utf-8") as file:
    json.dump(manifest, file, ensure_ascii=False, indent=2)
    file.write("\n")

with (Path(os.environ["CODEX_HOME"]) / "config.toml").open("a", encoding="utf-8") as file:
    file.write('\n[shell_environment_policy]\ninherit = "none"\n[shell_environment_policy.set]\n')
    for key in ("PATH", "CODEX_HOME"):
        file.write(f"{key} = {json.dumps(os.environ[key])}\n")
PY

codex login status
skill-up --config "$stage/skill-up.yaml" run "$config" --output-dir "$2"
