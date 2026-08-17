#!/usr/bin/env python3
"""stop hook: pede versionamento (git commit) quando o agente termina com mudanças grandes."""

from __future__ import annotations

import json
import subprocess
import sys

MIN_FILES = 5
MIN_LINES = 80


def emit(payload: dict) -> None:
    sys.stdout.write(json.dumps(payload, ensure_ascii=False))
    sys.stdout.write("\n")


def git(*args: str) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        ["git", *args],
        capture_output=True,
        text=True,
        check=False,
    )


def is_git_repo() -> bool:
    return git("rev-parse", "--is-inside-work-tree").stdout.strip() == "true"


def is_untracked(path: str) -> bool:
    return git("ls-files", "--error-unmatch", path).returncode != 0


def change_stats() -> tuple[int, int]:
    porcelain = git("status", "--porcelain").stdout.strip()
    if not porcelain:
        return 0, 0

    files: set[str] = set()
    for line in porcelain.splitlines():
        if len(line) < 4:
            continue
        path = line[3:].strip()
        if " -> " in path:
            path = path.split(" -> ", 1)[1].strip()
        base = path.rsplit("/", 1)[-1]
        if base.startswith(".env") and base != ".env.example":
            continue
        files.add(path)

    tracked_lines = 0
    for line in git("diff", "--numstat", "HEAD").stdout.splitlines():
        parts = line.split("\t")
        if len(parts) < 3:
            continue
        a, b = parts[0], parts[1]
        if a.isdigit():
            tracked_lines += int(a)
        if b.isdigit():
            tracked_lines += int(b)

    untracked_count = sum(1 for f in files if is_untracked(f))
    return len(files), tracked_lines + untracked_count


def main() -> int:
    try:
        raw = sys.stdin.read()
        data = json.loads(raw) if raw.strip() else {}
    except json.JSONDecodeError:
        emit({})
        return 0

    if data.get("status") != "completed":
        emit({})
        return 0

    if int(data.get("loop_count") or 0) >= 2:
        emit({})
        return 0

    if not is_git_repo():
        emit({})
        return 0

    files, lines = change_stats()
    if files < MIN_FILES and lines < MIN_LINES:
        emit({})
        return 0

    emit(
        {
            "followup_message": (
                "Versionar agora: há mudanças grandes não commitadas "
                f"({files} arquivos, ~{lines} linhas). "
                "Crie um git commit seguindo o protocolo do repositório "
                "(git status + diff + log; mensagem via HEREDOC; "
                "não commitar .env/secrets; não dar push). "
                "Depois confirme com git status."
            )
        }
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
