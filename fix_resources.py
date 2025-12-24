import os
import re

# 定义替换规则
replacements = {
    r"\$r\('sys\.media\.ohos_ic_public_delete'\)": "'🗑️'",
    r"\$r\('sys\.media\.ohos_ic_public_favor_filled'\)": "'❤️'",
    r"\$r\('sys\.media\.ohos_ic_public_favor'\)": "'🤍'",
    r"\$r\('sys\.media\.ohos_ic_public_collect'\)": "'📁'",
    r"\$r\('sys\.media\.ohos_ic_public_photo'\)": "'📷'",
    r"\$r\('sys\.media\.ohos_ic_public_search'\)": "'🔍'",
    r"\$r\('sys\.media\.ohos_ic_public_settings'\)": "'⚙️'",
    r"\$r\('app\.media\.app_icon'\)": "Text('📱')",
}

# 遍历所有.ets文件
root_path = r"d:\ophm\TravelNote\entry\src\main\ets"
for root, dirs, files in os.walk(root_path):
    for file in files:
        if file.endswith('.ets'):
            file_path = os.path.join(root, file)
            with open(file_path, 'r', encoding='utf-8') as f:
                content = f.read()
            
            modified = False
            for pattern, replacement in replacements.items():
                if re.search(pattern, content):
                    content = re.sub(pattern, replacement, content)
                    modified = True
            
            if modified:
                with open(file_path, 'w', encoding='utf-8') as f:
                    f.write(content)
                print(f"Updated: {file_path}")

print("Done!")
