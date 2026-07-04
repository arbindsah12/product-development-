from pathlib import Path
import re

files = ["index.html", "services.html", "projects.html", "events.html", "articles.html"]
pattern = re.compile(r'(src=["\"])(https://images\.unsplash\.com/[^"\']*?)(\"|\')')

changed = []
for fname in files:
    path = Path(fname)
    text = path.read_text(encoding="utf-8")
    def repl(match):
        prefix = match.group(1)
        url = match.group(2)
        suffix = match.group(3)
        if "images.unsplash.com" in url and "&" in url:
            return prefix + url.replace("&", "&amp;") + suffix
        return match.group(0)
    new_text = pattern.sub(repl, text)
    if new_text != text:
        path.write_text(new_text, encoding="utf-8")
        changed.append(fname)

print("Updated files:", changed)
