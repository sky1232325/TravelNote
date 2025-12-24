import os
import re

workspace_path = r"d:\ophm\TravelNote"
entry_path = os.path.join(workspace_path, "entry", "src", "main", "ets")

def fix_file(file_path):
    with open(file_path, 'r', encoding='utf-8') as f:
        lines = f.readlines()
    
    original_lines = lines[:]
    new_lines = []
    i = 0
    
    while i < len(lines):
        line = lines[i]
        # 检查是否包含 .fillColor 或 .objectFit (只删除这些行)
        if '.fillColor(' in line or '.objectFit(' in line:
            # 跳过这一行
            i += 1
            continue
        else:
            new_lines.append(line)
            i += 1
    
    if new_lines != original_lines:
        with open(file_path, 'w', encoding='utf-8') as f:
            f.writelines(new_lines)
        return True
    
    return False

# 遍历所有 .ets 文件
updated_files = []
for root, dirs, files in os.walk(entry_path):
    for file in files:
        if file.endswith('.ets'):
            file_path = os.path.join(root, file)
            if fix_file(file_path):
                updated_files.append(file)

print(f"更新了 {len(updated_files)} 个文件:")
for file in updated_files:
    print(f"  - {file}")
