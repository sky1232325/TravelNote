import os
import re

# 定义替换规则
replacements = [
    (r"Image\(Text\('(.+?)'\)\)", r"Text('\1')"),
    (r"@Prop icon: Resource = Text\('(.+?)'\)", r"@Prop icon: string = '\1'"),
]

# 遍历所有.ets文件
root_path = r"d:\ophm\TravelNote\entry\src\main\ets"
for root, dirs, files in os.walk(root_path):
    for file in files:
        if file.endswith('.ets'):
            file_path = os.path.join(root, file)
            with open(file_path, 'r', encoding='utf-8') as f:
                content = f.read()
            
            modified = False
            for pattern, replacement in replacements:
                if re.search(pattern, content):
                    content = re.sub(pattern, replacement, content)
                    modified = True
            
            if modified:
                with open(file_path, 'w', encoding='utf-8') as f:
                    f.write(content)
                print(f"Updated: {file_path}")

print("Done!")
