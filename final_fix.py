import os
import re

replacements = [
    (r"Image\('([^']+)'\)", r"Text('\1').fontSize(20)"),
]

root_path = r"d:\ophm\TravelNote\entry\src\main\ets"
for root, dirs, files in os.walk(root_path):
    for file in files:
        if file.endswith('.ets'):
            file_path = os.path.join(root, file)
            with open(file_path, 'r', encoding='utf-8') as f:
                content = f.read()
            
            original_content = content
            for pattern, replacement in replacements:
                content = re.sub(pattern, replacement, content)
            
            if content != original_content:
                with open(file_path, 'w', encoding='utf-8') as f:
                    f.write(content)
                print(f"Updated: {file_path}")

print("Done!")
