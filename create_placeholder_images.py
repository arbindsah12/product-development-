#!/usr/bin/env python3
from PIL import Image, ImageDraw
import os

# Create simple placeholder images
images_dir = 'images'
if not os.path.exists(images_dir):
    os.makedirs(images_dir)

# Define placeholder images with appropriate colors/sizes
placeholders = {
    'analytics.jpg': (1800, 800, (41, 128, 185)),  # Blue
    'prototype.jpg': (1800, 800, (46, 204, 113)),  # Green
    'event.jpg': (1800, 800, (155, 89, 182)),      # Purple
    'articles.jpg': (1800, 800, (230, 126, 34)),   # Orange
    'ai-assistant.jpg': (800, 500, (41, 128, 185)),
    'chatbot.jpg': (800, 500, (52, 73, 94)),
    'dashboard.jpg': (800, 500, (46, 204, 113)),
    'inquiry.jpg': (800, 500, (230, 126, 34)),
    'contact-bg.jpg': (1800, 800, (52, 152, 219)),
    'healthcare.jpg': (900, 600, (41, 128, 185)),
    'retail.jpg': (900, 600, (155, 89, 182)),
    'education.jpg': (900, 600, (46, 204, 113)),
    'finance.jpg': (900, 600, (230, 126, 34)),
    'enterprise.jpg': (900, 600, (192, 57, 43)),
    'demo.jpg': (1200, 700, (52, 73, 94)),
    'workshop.jpg': (600, 400, (41, 128, 185)),
    'developers.jpg': (600, 400, (46, 204, 113)),
    'meeting.jpg': (600, 400, (155, 89, 182)),
    'planning.jpg': (700, 500, (230, 126, 34)),
    'seminar.jpg': (700, 500, (52, 73, 94)),
    'briefing.jpg': (700, 500, (46, 204, 113)),
    'maya.jpg': (400, 500, (52, 73, 94)),
    'daniel.jpg': (400, 500, (41, 128, 185)),
    'priya.jpg': (400, 500, (46, 204, 113)),
    'oliver.jpg': (400, 500, (155, 89, 182)),
    'sarah.jpg': (400, 500, (230, 126, 34)),
}

print("Creating placeholder images...")
created = 0

for filename, (width, height, color) in placeholders.items():
    filepath = os.path.join(images_dir, filename)
    
    # Create a solid color image with text
    img = Image.new('RGB', (width, height), color=color)
    draw = ImageDraw.Draw(img)
    
    # Add text label
    text = filename.replace('.jpg', '').replace('-', ' ').title()
    # Get text bbox to center it
    bbox = draw.textbbox((0, 0), text)
    text_width = bbox[2] - bbox[0]
    text_height = bbox[3] - bbox[1]
    x = (width - text_width) // 2
    y = (height - text_height) // 2
    
    # Draw text
    draw.text((x, y), text, fill='white')
    
    # Save image
    img.save(filepath, 'JPEG')
    print(f"  Created: {filename}")
    created += 1

print(f"\nSuccessfully created {created} placeholder images!")
print("All local image references are now functional.")
