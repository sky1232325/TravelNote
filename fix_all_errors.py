import os
import re

workspace_path = r"d:\ophm\TravelNote"
entry_path = os.path.join(workspace_path, "entry", "src", "main", "ets")

# 资源映射
resource_map = {
    r"\$r\('app\.media\.app_icon'\)": "'📱'",
    r"\$r\('sys\.media\.ohos_ic_public_home'\)": "'🏠'",
    r"\$r\('sys\.media\.ohos_ic_public_community_messages'\)": "'💬'",
    r"\$r\('sys\.media\.ohos_ic_public_app'\)": "'📱'",
    r"\$r\('sys\.media\.ohos_ic_public_contacts'\)": "'👤'",
    r"\$r\('sys\.media\.ohos_ic_public_favor_filled'\)": "'❤️'",
    r"\$r\('sys\.media\.ohos_ic_public_favor'\)": "'🤍'",
    r"\$r\('sys\.media\.ohos_ic_public_collect'\)": "'⭐'",
    r"\$r\('sys\.media\.ohos_ic_public_delete'\)": "'🗑️'",
    r"\$r\('sys\.media\.ohos_ic_public_search'\)": "'🔍'",
    r"\$r\('sys\.media\.ohos_ic_public_settings'\)": "'⚙️'",
    r"\$r\('sys\.media\.ohos_ic_public_photo'\)": "'📷'",
    r"\$r\('sys\.media\.ohos_ic_public_location'\)": "'📍'",
    r"\$r\('sys\.media\.ohos_ic_public_arrow_left'\)": "'←'",
    r"\$r\('sys\.media\.ohos_ic_public_arrow_right'\)": "'→'",
    r"\$r\('sys\.media\.ohos_ic_public_edit'\)": "'✏️'",
    r"\$r\('sys\.media\.ohos_ic_public_cancel'\)": "'✕'",
    r"\$r\('sys\.media\.ohos_ic_public_add'\)": "'➕'",
}

# 其他修复
other_fixes = [
    # 删除 .text() 调用
    (r'\.text\(this\.\w+\)\s*\n\s*\.onChange', '.onChange'),
    # 删除 Column 的 .fontColor
    (r'\.fontColor\(Color\.White\)\s*$', '', 'CommunityTab.ets'),
]

def fix_file(file_path):
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    original_content = content
    changes = []
    
    # 替换资源引用
    for pattern, replacement in resource_map.items():
        # 将 Image($r(...)) 替换为 Text('emoji').fontSize(20)
        image_pattern = r'Image\(' + pattern + r'\)'
        new_pattern = 'Text(' + replacement + ').fontSize(20)'
        new_content = re.sub(image_pattern, new_pattern, content)
        if new_content != content:
            changes.append(f"  替换 {pattern} -> Text({replacement})")
            content = new_content
    
    if content != original_content:
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(content)
        return True, changes
    
    return False, []

# 遍历所有 .ets 文件
updated_files = []
for root, dirs, files in os.walk(entry_path):
    for file in files:
        if file.endswith('.ets'):
            file_path = os.path.join(root, file)
            modified, changes = fix_file(file_path)
            if modified:
                updated_files.append((file, changes))

# 打印结果
print(f"更新了 {len(updated_files)} 个文件:")
for file, changes in updated_files:
    print(f"\n{file}:")
    for change in changes:
        print(change)
