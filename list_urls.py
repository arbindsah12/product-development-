import re
from pathlib import Path

urls = set()

# Read all HTML files
for fpath in ['index.html', 'services.html', 'projects.html', 'events.html', 'articles.html']:
    p = Path(fpath)
    if p.exists():
        text = p.read_text(encoding='utf-8')
        matches = re.findall(r'https://images\.unsplash\.com/photo-[^\s"\')\]]+', text)
        urls.update(matches)

# Also check CSS
if Path('styles.css').exists():
    text = Path('styles.css').read_text(encoding='utf-8')
    matches = re.findall(r'https://images\.unsplash\.com/photo-[^\s"\')\]]+', text)
    urls.update(matches)

print(f"Found {len(urls)} unique image URLs:\n")
for i, url in enumerate(sorted(urls), 1):
    print(f"{i}. {url}")
