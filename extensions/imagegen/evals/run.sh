#!/usr/bin/env bash
set -euo pipefail

usage() {
  printf '用法　bash %s --validate\n      bash %s [--dry-run] [--suite quick|full] [--case ID]... <imagegen 技能目录> <报告输出目录>\n' "$0" "$0" >&2
  exit 2
}

validate_only=false
if [[ ${1:-} == --validate ]]; then
  [[ $# == 1 ]] || usage
  validate_only=true
  shift
fi
dry_run=false
case_suite=quick
case_ids=
while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) dry_run=true; shift ;;
    --suite)
      [[ ${2:-} == quick || ${2:-} == full ]] || usage
      case_suite=$2
      shift 2 ;;
    --case)
      [[ ${2:-} =~ ^[a-z0-9-]+$ ]] || usage
      case_ids+=" $2"
      shift 2 ;;
    --*) usage ;;
    *) break ;;
  esac
done
if [[ $validate_only == false ]]; then
  [[ $# == 2 && -f "$1/SKILL.md" ]] || usage
fi

eval_dir=$(cd "$(dirname "$0")" && pwd)
visual_guide="$eval_dir/../technical-visuals.md"
[[ -f "$visual_guide" ]] || { printf '缺少 ImageGen 配图指南：%s\n' "$visual_guide" >&2; exit 1; }
skill_up_version=$(sed -n 's/^version=//p' "$eval_dir/../../../skill-up.lock")
codex_version=0.172.0
pillow_version=12.2.0
[[ $(skill-up --version) == "skill-up version $skill_up_version" ]] || {
  printf '请使用 skill-up %s\n' "$skill_up_version" >&2
  exit 1
}

stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
suite="$stage/suite"
skill="$suite/skills/imagegen"
mkdir -p "$suite/evals" "$suite/skills"
printf '{}\n' > "$stage/skill-up.yaml"
config="$suite/evals/eval.yaml"

if [[ $validate_only == true ]]; then
  mkdir -p "$skill"
  printf '%s\n' '---' 'name: imagegen' 'description: Offline validation fixture.' '---' > "$skill/SKILL.md"
  python3 "$eval_dir/prepare.py" "$suite/evals" full '' --validate
  skill-up --config "$stage/skill-up.yaml" validate "$config"
  ruby -ryaml - "$suite" <<'RUBY'
root = ARGV.fetch(0)
config = YAML.safe_load(File.read(File.join(root, 'evals/eval.yaml')))
rows = File.readlines(File.join(root, 'evals/cases.tsv'), chomp: true).drop(1)
expected_files = rows.map do |row|
  case_id, _, _, _, media, = row.split("\t")
  file = "evals/cases/#{case_id}.yaml"
  entry = YAML.safe_load(File.read(File.join(root, file)))
  abort "#{file}: 用例 ID 与清单不一致" unless entry['id'] == case_id
  fixture = "evals/fixtures/#{case_id}"
  unless entry.dig('context', 'repo_fixture') == fixture && File.directory?(File.join(root, fixture))
    abort "#{file}: 夹具路径与清单不一致或不存在"
  end
  checker = "evals/check-#{media}.py"
  unless entry.dig('judge', 'script_path') == checker && File.file?(File.join(root, checker))
    abort "#{file}: 判定脚本与清单不一致或不存在"
  end
  file
end
abort '生成的用例列表与清单不一致' unless config.dig('cases', 'files') == expected_files
RUBY
  exit
fi

skill_source=$(cd "$1" && pwd -P)
if [[ -n $(find "$skill_source" -type l -print -quit) ]]; then
  printf '请提供不含内部符号链接的 imagegen 技能目录\n' >&2
  exit 1
fi
cp -R "$skill_source" "$skill"
mkdir -p "$skill/references"
cp "$visual_guide" "$skill/references/technical-visuals.md"
if ! grep -Fq 'references/technical-visuals.md' "$skill/SKILL.md"; then
  printf '\nFor technical change illustrations, follow [the technical illustration guide](references/technical-visuals.md).\n' >> "$skill/SKILL.md"
fi

python3 "$eval_dir/prepare.py" "$suite/evals" "$case_suite" "$case_ids"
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

[skills.bundled]
enabled = false
TOML

python3 - "$suite" "$2" "$case_suite" "$skill_up_version" "$codex_version" "$pillow_version" <<'PY'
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
    "suite": sys.argv[3],
    "versions": dict(zip(("skill-up", "codex", "Pillow"), sys.argv[4:])),
    "sha256": {p.relative_to(suite).as_posix(): sha256(p.read_bytes()).hexdigest() for p in inputs},
}
with (report / "inputs.json").open("x", encoding="utf-8") as file:
    json.dump(manifest, file, ensure_ascii=False, indent=2)
    file.write("\n")

with (Path(os.environ["CODEX_HOME"]) / "config.toml").open("a", encoding="utf-8") as file:
    file.write('\n[shell_environment_policy]\ninherit = "none"\n[shell_environment_policy.set]\n')
    file.write(f"PATH = {json.dumps(os.environ['PATH'])}\n")
    skills_dir = Path.home() / ".agents/skills"
    host_skills = set(skills_dir.rglob("SKILL.md")) | set(skills_dir.glob("*/SKILL.md"))
    for path in sorted(host_skills):
        file.write(f"\n[[skills.config]]\npath = {json.dumps(str(path.resolve()))}\nenabled = false\n")
PY

codex login status
skill-up --config "$stage/skill-up.yaml" run "$config" --output-dir "$2"

# Check the outputs even when skill-up reports success.
python3 -B - "$2/iteration-1" "$suite/evals/cases.tsv" "$eval_dir" <<'PY'
import csv
import json
from pathlib import Path
import sys

sys.path.insert(0, sys.argv[3])
from check_artifacts import check

report = Path(sys.argv[1])
reports = {}
for name in ("result.json", "report.json", "report.html"):
    try:
        contents = (report / name).read_text(encoding="utf-8")
        if name.endswith(".json"):
            reports[name] = json.loads(contents)
        elif not contents.rstrip().endswith("</html>"):
            raise ValueError("HTML 报告为空或不完整")
    except (OSError, ValueError) as error:
        sys.exit(f"评测报告检查失败（{name}）：{error}")

with Path(sys.argv[2]).open(encoding="utf-8", newline="") as catalogue:
    expected = {sample["id"]: sample["media"] for sample in csv.DictReader(catalogue, delimiter="\t")}
summary = reports["result.json"]
results = summary.get("case_results") if isinstance(summary, dict) else None
if not isinstance(results, list) or len(results) != len(expected):
    sys.exit("评测报告缺少用例结果或用例结果重复")

for result in results:
    if not isinstance(result, dict):
        sys.exit("评测报告包含无效的用例结果")
    case_id = result.get("case_id")
    if (not isinstance(case_id, str) or case_id not in expected
            or result.get("configuration") != "with_skill" or result.get("status") != "PASS"):
        sys.exit(f"评测报告包含非预期的用例结果：{case_id}")
    output = report / case_id / "with_skill/outputs/workspace/output"
    try:
        check(expected.pop(case_id), output)
    except (OSError, ValueError) as error:
        sys.exit(f"用例 {case_id} 的归档产物检查失败：{error}")
PY
