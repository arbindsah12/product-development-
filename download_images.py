import re
import urllib.request
import ssl
from pathlib import Path
from urllib.parse import urlparse

# Create images directory
images_dir = Path("images")
images_dir.mkdir(exist_ok=True)

# SSL context to handle certificate issues
ctx = ssl.create_default_context()
ctx.check_hostname = False
ctx.verify_mode = ssl.CERT_NONE

# Extract all unique image URLs
urls = set()
for file_pattern in ['*.html', '*.css']:
    for fpath in Path('.').glob(file_pattern):
        text = fpath.read_text(encoding='utf-8')
        # Extract all image URLs
        matches = re.findall(r'https://images\.unsplash\.com/photo-[^\s"\')\]]+', text)
        urls.update(matches)

print(f"Found {len(urls)} unique image URLs")

# Download each image
url_map = {}  # Map old URL to new local path
for url in sorted(urls):
    try:
        # Extract photo ID from URL
        photo_match = re.search(r'photo-([a-zA-Z0-9\-]+)', url)
        if photo_match:
            photo_id = photo_match.group(1)
            filename = f"unsplash-{photo_id}.jpg"
            filepath = images_dir / filename
            
            if not filepath.exists():
                print(f"Downloading: {filename}...")
                # Download the image
                req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})
                with urllib.request.urlopen(req, context=ctx, timeout=10) as response:
                    with open(filepath, 'wb') as f:
                        f.write(response.read())
                print(f"  ✓ Saved to {filepath}")
            else:
                print(f"Already exists: {filename}")
            
            url_map[url] = f"images/{filename}"
    except Exception as e:
        print(f"ERROR downloading {url}: {e}")

print(f"\nSuccessfully mapped {len(url_map)} images")

# Update all HTML and CSS files to use local images
for file_pattern in ['*.html', '*.css']:
    for fpath in Path('.').glob(file_pattern):
        text = fpath.read_text(encoding='utf-8')
        original = text
        
        for old_url, new_path in url_map.items():
            text = text.replace(old_url, new_path)
        
        if text != original:
            fpath.write_text(text, encoding='utf-8')
            print(f"Updated: {fpath.name}")

print("\nAll images downloaded and references updated!")
