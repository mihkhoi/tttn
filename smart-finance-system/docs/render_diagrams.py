#!/usr/bin/env python3
"""
Extract Mermaid diagrams from uml-diagrams.md, render them as PNG images,
and update the markdown file to embed the images.
"""

import re
import os
import subprocess
import sys

MD_FILE = "D:/Code/tttn/tttn/smart-finance-system/docs/uml-diagrams.md"
IMG_DIR = "D:/Code/tttn/tttn/smart-finance-system/docs/images"
MMDC = "D:/Code/tttn/tttn/smart-finance-system/docs/node_modules/.bin/mmdc.cmd"

os.makedirs(IMG_DIR, exist_ok=True)

with open(MD_FILE, "r", encoding="utf-8") as f:
    content = f.read()

# Split by mermaid code blocks
pattern = r'```mermaid\n(.*?)```'
matches = list(re.finditer(pattern, content, re.DOTALL))

print(f"Found {len(matches)} mermaid diagrams")

diagram_names = []
replacements = []

for idx, match in enumerate(matches):
    mermaid_code = match.group(1).strip()
    
    # Determine diagram type and topic from surrounding context
    # Look backwards in content to find the nearest heading
    pre_text = content[:match.start()]
    heading_match = list(re.finditer(r'^#{1,4}\s+(.+)$', pre_text, re.MULTILINE))
    
    if heading_match:
        last_heading = heading_match[-1].group(1).strip()
    else:
        last_heading = f"Diagram {idx+1}"
    
    # Generate a clean filename
    # Get section number like "1.1" or "1.2"
    section_match = re.search(r'(\d+\.\d+)\s+', last_heading)
    if section_match:
        section = section_match.group(1).replace('.', '-')
        # Get topic name
        topic = last_heading.split('—')[-1].strip() if '—' in last_heading else last_heading.split()[-1].strip()
        topic_clean = re.sub(r'[^\w\s-]', '', topic).strip().replace(' ', '_')[:30]
        fname = f"diagram-{section}-{topic_clean}"
    else:
        fname = f"diagram-{idx+1:02d}"
    
    fname = re.sub(r'[<>:"/\\|?*]', '', fname)  # sanitize filename
    mmd_path = os.path.join(IMG_DIR, f"{fname}.mmd")
    png_path = os.path.join(IMG_DIR, f"{fname}.png")
    
    diagram_names.append((fname, last_heading))
    
    # Write .mmd file
    with open(mmd_path, "w", encoding="utf-8") as mmd_f:
        mmd_f.write(mermaid_code)
    
    # Render PNG
    print(f"  Rendering {fname}... ({last_heading})")
    try:
        result = subprocess.run(
            [MMDC, "-i", mmd_path, "-o", png_path, "-w", "1200", "-H", "900",
             "--backgroundColor", "white", "-q"],
            capture_output=True, text=True, timeout=60
        )
        if result.returncode == 0:
            print(f"    ✓ {png_path}")
        else:
            print(f"    ✗ Error: {result.stderr[:200]}")
            # Try without -q flag
            result2 = subprocess.run(
                [MMDC, "-i", mmd_path, "-o", png_path, "-w", "1200", "-H", "900",
                 "--backgroundColor", "white"],
                capture_output=True, text=True, timeout=60
            )
            if result2.returncode == 0:
                print(f"    ✓ {png_path} (retry)")
            else:
                print(f"    ✗ {result2.stderr[:200]}")
                continue
    except Exception as e:
        print(f"    ✗ Exception: {e}")
        continue
    
    # Build replacement: mermaid code block -> image embed
    rel_path = f"images/{fname}.png"
    img_embed = f"![{last_heading}]({rel_path})"
    
    # Keep the mermaid source as a comment for reference
    new_block = f"""```mermaid
{mermaid_code}
```

*Sơ đồ {last_heading}*

{img_embed}"""
    
    replacements.append((match.start(), match.end(), new_block))

# Apply replacements in reverse order (to preserve positions)
for start, end, new_text in reversed(replacements):
    content = content[:start] + new_text + content[end:]

# Write updated markdown
with open(MD_FILE, "w", encoding="utf-8") as f:
    f.write(content)

print(f"\n✅ Updated {MD_FILE} with {len(replacements)} embedded images")
print(f"📁 Images saved in {IMG_DIR}")
