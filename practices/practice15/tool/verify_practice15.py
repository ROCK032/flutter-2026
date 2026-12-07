"""Check the prepared interview bank and local Markdown links."""
from pathlib import Path
import re

root = Path(__file__).resolve().parents[1]
interview = (root / "INTERVIEW.md").read_text(encoding="utf-8")
bank = interview.split("## Twenty questions\n", 1)[1].split("## Three stories", 1)[0]
questions = re.findall(r"^### (\d+)\. ([^\n]+)\n(.*?)(?=^### |\Z)", bank, re.M | re.S)
assert [int(item[0]) for item in questions] == list(range(1, 21))
for number, title, answer in questions:
    lines = [line for line in answer.splitlines() if line.strip()]
    assert len(lines) == 3, (number, "expected three sentence lines")
    assert all(line.endswith(".") for line in lines), (number, lines)
    paths = re.findall(r"`([^`\n]+\.dart)`", answer)
    assert paths, (number, "missing source file")
    assert all((root / path).is_file() for path in paths), (number, paths)

documents = [
    root / "README.md", root / "PRACTICE15.md", root / "NOTES.md",
    root / "docs/cv-evidence.md", root / "docs/practice14-release.md",
    root / "warmups/README.md",
]
for document in documents:
    text = document.read_text(encoding="utf-8")
    for target in re.findall(r"\]\(([^)]+)\)", text):
        if "://" in target or target.startswith("#"):
            continue
        path = target.split("#", 1)[0]
        assert (document.parent / path).exists(), (document, target)
assert (root / "docs/list.png").is_file()
assert (root / "docs/offline.png").is_file()
assert (root / "docs/cv.pdf").is_file()
print("Verified 20 three-line answers, their source paths and local document links")
