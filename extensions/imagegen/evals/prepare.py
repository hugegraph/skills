"""根据固定样本表准备可运行的 skill-up 工作区。"""

import argparse
import csv
from pathlib import Path
import re
import subprocess
import sys


EVAL_DIR = Path(__file__).resolve().parent
FIELDS = ["id", "repo", "base", "head", "media", "suite"]
FORMATS = {
    "png": "使用静态 PNG。",
    "gif": "使用可无限循环播放的 GIF，并核对帧和停留时长。",
}
WORKSPACE_RULES = """# 评测工作区

本用例评测 `.codex/skills/imagegen/SKILL.md` 的内置生图流程，制作配图前先阅读该技能。
请求中的 PR 链接用来标识样本，PR 的唯一技术来源是 `pr.diff`。
将两份最终成品直接保存在 `output/`，使用两个不同的文件名。{format_rule}中间文件不要放入 `output/`。
"""


def load_catalogue():
    with (EVAL_DIR / "cases.tsv").open(encoding="utf-8", newline="") as stream:
        reader = csv.DictReader(stream, delimiter="\t")
        if reader.fieldnames != FIELDS:
            raise ValueError("cases.tsv 表头无效")
        cases = list(reader)

    seen_ids = set()
    for sample in cases:
        if None in sample or any(not sample[field] for field in FIELDS):
            raise ValueError("cases.tsv 含空字段或意外列")
        case_id = sample["id"]
        if not re.fullmatch(r"[a-z0-9-]+", case_id) or case_id in seen_ids:
            raise ValueError(f"无效或重复的用例 ID: {case_id}")
        seen_ids.add(case_id)
        if not re.fullmatch(r"[\w.-]+/[\w.-]+", sample["repo"]) or not all(
            re.fullmatch(r"[0-9a-f]{40}", sample[key]) for key in ("base", "head")
        ):
            raise ValueError(f"{case_id} 缺少有效的仓库或提交 SHA")
        if sample["media"] not in FORMATS or sample["suite"] not in {"quick", "full"}:
            raise ValueError(f"{case_id} 的媒介或评测组无效")

    case_files = {path.stem for path in (EVAL_DIR / "cases").glob("*.yaml")}
    if seen_ids != case_files:
        mismatch = ", ".join(sorted(seen_ids ^ case_files))
        raise ValueError(f"样本表和用例文件不一致: {mismatch}")
    return cases


def prepare_fixture(target, sample, validate_only):
    target.mkdir(parents=True)
    patch_path = target / "pr.diff"
    if validate_only:
        patch_path.write_text("仅供离线验证路径的占位文件。\n", encoding="utf-8")
    else:
        resource = f"repos/{sample['repo']}/compare/{sample['base']}...{sample['head']}"
        with patch_path.open("wb") as patch:
            subprocess.run(["gh", "api", "-H", "Accept: application/vnd.github.diff", resource],
                           stdout=patch, check=True)
        with patch_path.open("rb") as patch:
            if not patch.readline().startswith(b"diff --git "):
                raise ValueError(f"{sample['id']} 未取得 GitHub diff")
    (target / "AGENTS.md").write_text(
        WORKSPACE_RULES.format(format_rule=FORMATS[sample["media"]]), encoding="utf-8"
    )


def prepare(target, suite, case_ids, validate_only):
    samples = [sample for sample in load_catalogue() if suite == "full" or sample["suite"] == suite]
    if case_ids:
        unknown = case_ids - {sample["id"] for sample in samples}
        if unknown:
            raise ValueError(f"{suite} 评测组没有以下用例: {', '.join(sorted(unknown))}")
        samples = [sample for sample in samples if sample["id"] in case_ids]
    if not samples:
        raise ValueError(f"{suite} 评测组没有用例")

    case_dir = target / "cases"
    case_dir.mkdir()
    checker = (EVAL_DIR / "check_artifacts.py").read_text(encoding="utf-8")
    for media in sorted({sample["media"] for sample in samples}):
        path = target / f"check-{media}.py"
        source = f"{checker}\n\nif __name__ == '__main__':\n    run({media!r})\n"
        compile(source, str(path), "exec")
        path.write_text(source, encoding="utf-8")

    files = []
    for sample in samples:
        case_id = sample["id"]
        prepare_fixture(target / "fixtures" / case_id, sample, validate_only)
        name = f"{case_id}.yaml"
        source = (EVAL_DIR / "cases" / name).read_text(encoding="utf-8").rstrip()
        judge = f"judge:\n  type: script\n  script_path: evals/check-{sample['media']}.py\n"
        (case_dir / name).write_text(f"{source}\n{judge}", encoding="utf-8")
        files.append(f"    - evals/cases/{name}\n")

    template = (EVAL_DIR / "eval.template.yaml").read_text(encoding="utf-8")
    marker = "  files: []\n"
    if template.count(marker) != 1:
        raise ValueError("eval.template.yaml 缺少用例列表占位符")
    (target / "eval.yaml").write_text(template.replace(marker, "  files:\n" + "".join(files)), encoding="utf-8")
    with (target / "cases.tsv").open("w", encoding="utf-8", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=FIELDS, delimiter="\t")
        writer.writeheader()
        writer.writerows(samples)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("target", type=Path)
    parser.add_argument("suite", choices=("quick", "full"))
    parser.add_argument("case_ids")
    parser.add_argument("--validate", action="store_true")
    args = parser.parse_args()
    try:
        prepare(args.target, args.suite, set(args.case_ids.split()), args.validate)
    except (OSError, SyntaxError, ValueError, subprocess.CalledProcessError) as error:
        sys.exit(str(error))
