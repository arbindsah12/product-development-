import re
import urllib.request
import ssl
from pathlib import Path

# SSL context
ctx = ssl.create_default_context()
ctx.check_hostname = False
ctx.verify_mode = ssl.CERT_NONE

# Image mappings - photo_id: (filename, one_url_sample)
images = {
    '1551288049-bebda4e38f71': ('analytics.jpg', 'https://images.unsplash.com/photo-1551288049-bebda4e38f71?auto=format&fit=crop&w=1800&q=80'),
    '1556761175-b413da4baf72': ('prototype.jpg', 'https://images.unsplash.com/photo-1556761175-b413da4baf72?auto=format&fit=crop&w=1800&q=80'),
    '1511578314322-379afb476865': ('event.jpg', 'https://images.unsplash.com/photo-1511578314322-379afb476865?auto=format&fit=crop&w=1800&q=80'),
    '1455390582262-044cdead277a': ('articles.jpg', 'https://images.unsplash.com/photo-1455390582262-044cdead277a?auto=format&fit=crop&w=1800&q=80'),
    '1531746790731-6c087fecd65a': ('ai-assistant.jpg', 'https://images.unsplash.com/photo-1531746790731-6c087fecd65a?auto=format&fit=crop&w=800&q=80'),
    '1516321318423-f06f85e504b3': ('chatbot.jpg', 'https://images.unsplash.com/photo-1516321318423-f06f85e504b3?auto=format&fit=crop&w=800&q=80'),
    '1460925895917-afdab827c52f': ('dashboard.jpg', 'https://images.unsplash.com/photo-1460925895917-afdab827c52f?auto=format&fit=crop&w=800&q=80'),
    '1553877522-43269d4ea984': ('inquiry.jpg', 'https://images.unsplash.com/photo-1553877522-43269d4ea984?auto=format&fit=crop&w=800&q=80'),
    '1497366754035-f200968a6e72': ('contact-bg.jpg', 'https://images.unsplash.com/photo-1497366754035-f200968a6e72?auto=format&fit=crop&w=1800&q=80'),
    '1576091160550-2173dba999ef': ('healthcare.jpg', 'https://images.unsplash.com/photo-1576091160550-2173dba999ef?auto=format&fit=crop&w=900&q=80'),
    '1556742502-ec7c0e9f34b1': ('retail.jpg', 'https://images.unsplash.com/photo-1556742502-ec7c0e9f34b1?auto=format&fit=crop&w=900&q=80'),
    '1522202176988-66273c2fd55f': ('education.jpg', 'https://images.unsplash.com/photo-1522202176988-66273c2fd55f?auto=format&fit=crop&w=900&q=80'),
    '1560264280-88b68371db39': ('finance.jpg', 'https://images.unsplash.com/photo-1560264280-88b68371db39?auto=format&fit=crop&w=900&q=80'),
    '1557804506-669a67965ba0': ('enterprise.jpg', 'https://images.unsplash.com/photo-1557804506-669a67965ba0?auto=format&fit=crop&w=900&q=80'),
    '1559136555-9303baea8ebd': ('demo.jpg', 'https://images.unsplash.com/photo-1559136555-9303baea8ebd?auto=format&fit=crop&w=1200&q=80'),
    '1552664730-d307ca884978': ('workshop.jpg', 'https://images.unsplash.com/photo-1552664730-d307ca884978?auto=format&fit=crop&w=600&q=80'),
    '1519389950473-47ba0277781c': ('developers.jpg', 'https://images.unsplash.com/photo-1519389950473-47ba0277781c?auto=format&fit=crop&w=600&q=80'),
    '1531482615713-2afd69097998': ('meeting.jpg', 'https://images.unsplash.com/photo-1531482615713-2afd69097998?auto=format&fit=crop&w=600&q=80'),
    '1517245386807-bb43f82c33c4': ('planning.jpg', 'https://images.unsplash.com/photo-1517245386807-bb43f82c33c4?auto=format&fit=crop&w=700&q=80'),
    '1551836022-d5d88e9218df': ('seminar.jpg', 'https://images.unsplash.com/photo-1551836022-d5d88e9218df?auto=format&fit=crop&w=700&q=80'),
    '1542744173-8e7e53415bb0': ('briefing.jpg', 'https://images.unsplash.com/photo-1542744173-8e7e53415bb0?auto=format&fit=crop&w=700&q=80'),
    '1494790108377-be9c29b29330': ('maya.jpg', 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=400&q=80'),
    '1500648767791-00dcc994a43e': ('daniel.jpg', 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=400&q=80'),
    '1573496359142-b8d87734a5a2': ('priya.jpg', 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=400&q=80'),
    '1519085360753-af0119f7cbe7': ('oliver.jpg', 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?auto=format&fit=crop&w=400&q=80'),
    '1580489944761-15a19d654956': ('sarah.jpg', 'https://images.unsplash.com/photo-1580489944761-15a19d654956?auto=format&fit=crop&w=400&q=80'),
}

print(f"Starting download of {len(images)} images...")

# Download each image
for photo_id, (filename, url) in images.items():
    filepath = Path('images') / filename
    if filepath.exists():
        print(f"✓ {filename} already exists")
        continue
    
    try:
        print(f"Downloading {filename}...")
        req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})
        with urllib.request.urlopen(req, context=ctx, timeout=15) as response:
            data = response.read()
            with open(filepath, 'wb') as f:
                f.write(data)
        print(f"  ✓ Saved ({len(data)} bytes)")
    except Exception as e:
        print(f"  ✗ Error: {str(e)[:80]}")

print("\nImages downloaded. Now updating HTML and CSS files...")

# Read all project files and create replacement map
replacements = {}
for photo_id, (filename, url) in images.items():
    replacements[url] = f"images/{filename}"
    # Also add variation without trailing params for older URLs
    base_url_pattern = f'https://images.unsplash.com/photo-{photo_id}'
    
# Update HTML files
html_files = ['index.html', 'services.html', 'projects.html', 'events.html', 'articles.html']
for html_file in html_files:
    p = Path(html_file)
    if p.exists():
        text = p.read_text(encoding='utf-8')
        original = text
        
        # Replace URLs
        for old_url, new_path in replacements.items():
            text = text.replace(old_url, new_path)
        
        # Also replace ampersand-encoded URLs
        for old_url, new_path in replacements.items():
            encoded = old_url.replace('&', '&amp;')
            text = text.replace(encoded, new_path)
        
        if text != original:
            p.write_text(text, encoding='utf-8')
            print(f"✓ Updated {html_file}")

# Update CSS file
css_file = Path('styles.css')
if css_file.exists():
    text = css_file.read_text(encoding='utf-8')
    original = text
    
    for old_url, new_path in replacements.items():
        text = text.replace(old_url, new_path)
    
    if text != original:
        css_file.write_text(text, encoding='utf-8')
        print(f"✓ Updated styles.css")

print("\nDone! All images are now local.")
