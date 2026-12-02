"""Exercise repository validation without an agent or external inputs."""

from pathlib import Path
import shutil
import subprocess
from tempfile import TemporaryDirectory


ROOT = Path(__file__).resolve().parents[1]
CONFIG = """schema_version: v1alpha1
environment: {type: none}
skills: [{source: local_path, path: .}]
engine: {name: codex}
cases: {files: [evals/cases/example.yaml]}
benchmark: {enabled: true}
"""
CASE = """id: example
title: Example
input: {prompt: Describe the change.}
"""
GROUPED_JUDGE = """judges:
  - id: functional
    type: script
    script_path: evals/missing-grouped-judge.py
"""


def main():
    with TemporaryDirectory() as directory:
        root = Path(directory)
        (root / "scripts").mkdir()
        launcher = shutil.copy2(ROOT / "scripts/eval", root / "scripts/eval")
        shutil.copy2(ROOT / "skill-up.lock", root)
        skill = root / "skills/example"
        case = skill / "evals/cases/example.yaml"
        case.parent.mkdir(parents=True)
        (skill / "SKILL.md").write_text("---\nname: example\ndescription: Example skill.\n---\n", encoding="utf-8")
        config = skill / "evals/eval.yaml"
        config.write_text(CONFIG, encoding="utf-8")
        case.write_text(CASE, encoding="utf-8")
        subprocess.run([launcher, "validate", "./skills/example/"], check=True)
        (skill.parent / "alias").symlink_to(skill.name, target_is_directory=True)
        subprocess.run([launcher, "validate", "skills/alias"], check=True)
        subprocess.run([launcher, "run", "skills/alias", "--dry-run"], check=True)

        for fragment, missing in (
            ("context: {repo_fixture: evals/missing-fixture}\n", "evals/missing-fixture"),
            ("judge: {type: script, script_path: evals/missing-judge.py}\n", "evals/missing-judge.py"),
            (GROUPED_JUDGE, "evals/missing-grouped-judge.py"),
        ):
            case.write_text(CASE + fragment, encoding="utf-8")
            expect_failure([launcher, "validate", "skills/example"], missing)

        case.write_text(CASE, encoding="utf-8")
        config.write_text(CONFIG + GROUPED_JUDGE, encoding="utf-8")
        expect_failure([launcher, "validate", "skills/example"], "evals/missing-grouped-judge.py")
        config.write_text(CONFIG, encoding="utf-8")

        extension = root / "extensions/missing"
        extension.mkdir(parents=True)
        expect_failure([launcher, "validate"], "extensions/missing/evals/run.sh")

        runner = extension / "evals/run.sh"
        runner.parent.mkdir()
        shutil.copy2(ROOT / "extensions/imagegen/evals/run.sh", runner)
        expect_failure([launcher, "validate", "extensions/missing"], "缺少 ImageGen 配图指南")


def expect_failure(command, missing):
    result = subprocess.run(command, text=True, capture_output=True, check=False)
    if result.returncode == 0 or missing not in result.stderr:
        raise SystemExit(f"Expected validation failure for {missing}\n{result.stdout}{result.stderr}")


if __name__ == "__main__":
    main()
