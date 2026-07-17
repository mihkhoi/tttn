#!/usr/bin/env python3
"""
Read uml-diagrams.md, fix all Mermaid encoding/syntax issues, 
extract each diagram, render to PNG, embed images back.
"""

import re
import os
import subprocess
import sys

MD_FILE = "D:/Code/tttn/tttn/smart-finance-system/docs/uml-diagrams.md"
IMG_DIR = "D:/Code/tttn/tttn/smart-finance-system/docs/images"
MMDC = "D:/Code/tttn/tttn/smart-finance-system/docs/node_modules/.bin/mmdc.cmd"

os.makedirs(IMG_DIR, exist_ok=True)

# Step 1: Read and fix the markdown
with open(MD_FILE, "r", encoding="utf-8") as f:
    content = f.read()

original_content = content

# Fix use case guillemets
content = content.replace("\u00abinclude\u00bb", "<<include>>")
content = content.replace("\u00abextend\u00bb", "<<extend>>")
# Fix corrupted variants
for bad, good in [
    ("\u00c2\u00abinclude\u00c2\u00bb", "<<include>>"),
    ("\u00c2\u00abextend\u00c2\u00bb", "<<extend>>"),
    ("\u00ab include \u00bb", "<<include>>"),
    ("\u00ab extend \u00bb", "<<extend>>"),
]:
    content = content.replace(bad, good)

# Fix curly braces inside square brackets in activity diagrams
def fix_braces_in_labels(mermaid_code):
    """Wrap [] labels containing {} in double quotes for mermaid compatibility"""
    lines = mermaid_code.split("\n")
    fixed = []
    for line in lines:
        # Find patterns like: --> N[PUT /api/budgets/{id}] or --> L[Gọi DELETE /api/.../{id}]
        # Replace with: --> N["PUT /api/budgets/{id}"]
        # Match [...{...] patterns
        new_line = re.sub(
            r'\[([^\]]*\{[^]]*\})\]',
            lambda m: '["' + m.group(1) + '"]',
            line
        )
        fixed.append(new_line)
    return "\n".join(fixed)

# Apply to all mermaid blocks
def fix_mermaid_block(match):
    code = match.group(1)
    fixed_code = fix_braces_in_labels(code)
    return "```mermaid\n" + fixed_code + "```"

content = re.sub(r'```mermaid\n(.*?)```', fix_mermaid_block, content, flags=re.DOTALL)

# Write fixed markdown (temporarily, to extract from)
with open(MD_FILE, "w", encoding="utf-8") as f:
    f.write(content)

# Step 2: Extract and render each diagram
pattern = r'```mermaid\n(.*?)```'
matches = list(re.finditer(pattern, content, re.DOTALL))

print(f"Found {len(matches)} mermaid diagrams")

# First, clean up old .mmd files
for f in os.listdir(IMG_DIR):
    if f.endswith('.mmd'):
        os.remove(os.path.join(IMG_DIR, f))

rendered_count = 0
replacements = []

for idx, match in enumerate(matches):
    start = match.start()
    end = match.end()
    mermaid_code = match.group(1).strip()

    # Get heading context for naming
    pre_text = content[:start]
    heading_matches = list(re.finditer(r'^#{2,4}\s+(.+)$', pre_text, re.MULTILINE))
    last_heading = heading_matches[-1].group(1).strip() if heading_matches else f"Diagram {idx+1}"

    # Extract section number (e.g., "1.1" from "### 1.1 Use Case ...")
    sec_match = re.search(r'(\d+\.\d+)', last_heading)
    section = sec_match.group(1) if sec_match else f"{idx+1:02d}"

    # Determine type from heading
    heading_lower = last_heading.lower()
    if "use case" in heading_lower:
        dtype = "usecase"
    elif "activity" in heading_lower:
        dtype = "activity"
    else:
        dtype = "sequence"

    # Create clean filename: e.g., "diagram-01-usecase-login"
    # Get topic from section heading
    topic_match = re.search(r'##\s+\d+\.\s+(.+)$', pre_text[:pre_text.rfind('###')] if '###' in pre_text else pre_text, re.MULTILINE)
    topic = ""
    if topic_match:
        topic = topic_match.group(1).strip().lower()
        # Simplify topic to ascii
        topic = re.sub(r'[^a-z0-9]', '-', topic)
        topic = re.sub(r'-+', '-', topic).strip('-')[:20]

    fname = f"d{section.replace('.', '-')}-{dtype}-{topic}" if topic else f"d{section.replace('.', '-')}-{dtype}"
    fname = re.sub(r'[^a-zA-Z0-9_-]', '', fname)

    mmd_path = os.path.join(IMG_DIR, f"{fname}.mmd")
    png_path = os.path.join(IMG_DIR, f"{fname}.png")

    # Write .mmd file as UTF-8 with BOM for Windows compatibility
    with open(mmd_path, "w", encoding="utf-8-sig") as mmd_f:
        mmd_f.write(mermaid_code)

    # Render to PNG
    result = subprocess.run(
        [MMDC, "-i", mmd_path, "-o", png_path, "-w", "1200", "-H", "900",
         "--backgroundColor", "white"],
        capture_output=True, text=False, timeout=60
    )

    if result.returncode == 0:
        rendered_count += 1
        print(f"  [{idx+1:2d}] {fname}.png  OK  ({last_heading})")
    else:
        stderr_str = result.stderr.decode('utf-8', errors='replace')[:200]
        print(f"  [{idx+1:2d}] {fname}.png  FAIL  ({last_heading})")
        print(f"       Error: {stderr_str}")

    # Build image embed
    rel_path = f"images/{fname}.png"
    img_embed = f"![{last_heading}]({rel_path})"

    # Keep mermaid source but add image after
    new_block = f"""```mermaid
{mermaid_code}
```

*Sơ đồ: {last_heading}*

{img_embed}"""

    replacements.append((start, end, new_block))

# Step 3: Apply replacements in reverse order
for start, end, new_text in reversed(replacements):
    content = content[:start] + new_text + content[end:]

with open(MD_FILE, "w", encoding="utf-8") as f:
    f.write(content)

print(f"\n{'='*50}")
print(f"Rendered: {rendered_count}/{len(matches)} diagrams")
print(f"Updated: {MD_FILE}")
print(f"Images:  {IMG_DIR}")
print(f"{'='*50}")

# Cleanup .mmd files
for f in os.listdir(IMG_DIR):
    if f.endswith('.mmd'):
        os.remove(os.path.join(IMG_DIR, f))
print("Cleaned up temp .mmd files")
