"""Genera el reporte Markdown de pruebas para GITHUB_STEP_SUMMARY y README.md."""
import argparse
import json
import os
import re
from collections import OrderedDict
from datetime import datetime, timezone
from pathlib import Path

ORDER = ["docs_sync.json", "hito2.json", "drop_schema.json", "alt_instance.json"]
START_MARKER = "<!-- TESTS:START -->"
END_MARKER = "<!-- TESTS:END -->"


def md_cell(val):
    return str(val).replace("|", r"\|").replace("\n", " ").strip()


def load_suites(reports_dir: Path):
    suites = []
    seen = set()
    for name in ORDER:
        p = reports_dir / name
        if p.exists():
            suites.append(json.loads(p.read_text(encoding="utf-8")))
            seen.add(name)
    for p in sorted(reports_dir.glob("*.json")):
        if p.name not in seen:
            suites.append(json.loads(p.read_text(encoding="utf-8")))
    return suites


def build_markdown(suites):
    total_ok = sum(sum(1 for c in s["checks"] if c["ok"]) for s in suites)
    total_fail = sum(sum(1 for c in s["checks"] if not c["ok"]) for s in suites)
    total = total_ok + total_fail
    now = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
    sha = os.environ.get("GITHUB_SHA", "")[:7]
    repo = os.environ.get("GITHUB_REPOSITORY", "")
    commit_info = f" · Commit [`{sha}`](https://github.com/{repo}/commit/{os.environ.get('GITHUB_SHA', '')})" if sha and repo else ""
    banner = "✅" if total_fail == 0 else "❌"

    lines = [
        f"{banner} **{total_ok} / {total} pruebas superadas** (`{now}`{commit_info})",
        "",
        "| Suite | Pasadas | Fallidas | Estado |",
        "| :--- | :---: | :---: | :---: |",
    ]
    for s in suites:
        ok = sum(1 for c in s["checks"] if c["ok"])
        fail = sum(1 for c in s["checks"] if not c["ok"])
        st = "✅" if fail == 0 else "❌"
        lines.append(f"| {md_cell(s['suite'])} | {ok} | {fail} | {st} |")

    all_tables = [t for s in suites for t in s.get("tables", [])]
    if all_tables:
        lines.extend([
            "",
            "<details>",
            "<summary>📊 Resultados reales de las consultas y T4 (Oracle Database 23 Free)</summary>",
            "",
        ])
        for t in all_tables:
            cols = t["columns"]
            rows = t["rows"]
            lines.append(f"**{md_cell(t['title'])}** ({len(rows)} fila{'s' if len(rows) != 1 else ''})")
            lines.append("")
            if cols:
                lines.append("| " + " | ".join(md_cell(c) for c in cols) + " |")
                lines.append("| " + " | ".join(":---" for _ in cols) + " |")
                for r in rows:
                    lines.append("| " + " | ".join(md_cell(v) for v in r) + " |")
                lines.append("")
        lines.extend(["</details>"])

    lines.extend([
        "",
        f"<details>",
        f"<summary>📋 Listado completo de las {total} pruebas ejecutadas</summary>",
        "",
    ])
    grouped = OrderedDict()
    for s in suites:
        for c in s["checks"]:
            grouped.setdefault(c["category"], []).append(c)

    for cat, items in grouped.items():
        cat_ok = sum(1 for c in items if c["ok"])
        lines.append(f"#### {md_cell(cat)} ({cat_ok}/{len(items)})")
        lines.append("")
        lines.append("| Estado | Prueba | Detalle |")
        lines.append("| :---: | :--- | :--- |")
        for c in items:
            st = "✅" if c["ok"] else "❌"
            det = f"`{md_cell(c['detail'])}`" if c["detail"] else "—"
            lines.append(f"| {st} | {md_cell(c['name'])} | {det} |")
        lines.append("")
    lines.extend(["</details>"])

    return "\n".join(lines).strip()


def update_readme(readme_path: Path, body: str):
    txt = readme_path.read_text(encoding="utf-8")
    pattern = re.compile(
        re.escape(START_MARKER) + r".*?" + re.escape(END_MARKER),
        re.DOTALL,
    )
    replacement = f"{START_MARKER}\n{body}\n{END_MARKER}"
    if not pattern.search(txt):
        raise SystemExit(f"Marcadores {START_MARKER} ... {END_MARKER} no encontrados en {readme_path}")
    new_txt = pattern.sub(lambda _: replacement, txt, count=1)
    readme_path.write_text(new_txt, encoding="utf-8")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("reports_dir", type=Path)
    parser.add_argument("--summary", action="store_true")
    parser.add_argument("--update-readme", action="store_true")
    parser.add_argument("--readme", type=Path, default=Path("README.md"))
    args = parser.parse_args()

    suites = load_suites(args.reports_dir)
    if not suites:
        raise SystemExit(f"No se encontraron archivos JSON en {args.reports_dir}")

    md = build_markdown(suites)

    if args.summary:
        summary_file = os.environ.get("GITHUB_STEP_SUMMARY")
        if summary_file:
            with open(summary_file, "a", encoding="utf-8") as f:
                f.write("## Reporte de Pruebas SQL — Hito 2\n\n" + md + "\n")
        else:
            print(md)

    if args.update_readme:
        update_readme(args.readme, md)


if __name__ == "__main__":
    main()
