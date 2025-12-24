# 修复资源引用的PowerShell脚本

# 定义替换规则
$replacements = @(
    @{ Pattern = '\$r\(''app\.media\.app_icon''\)'; Replacement = '\$r(''sys.media.ohos_app_icon'')' },
    @{ Pattern = '\$r\(''sys\.media\.ohos_ic_public_delete''\)'; Replacement = '\$r(''sys.symbol.ohos_trash'')' },
    @{ Pattern = '\$r\(''sys\.media\.ohos_ic_public_favor_filled''\)'; Replacement = '\$r(''sys.symbol.ohos_star_filled'')' },
    @{ Pattern = '\$r\(''sys\.media\.ohos_ic_public_favor''\)'; Replacement = '\$r(''sys.symbol.ohos_star'')' },
    @{ Pattern = '\$r\(''sys\.media\.ohos_ic_public_collect''\)'; Replacement = '\$r(''sys.symbol.ohos_folder_badge_plus'')' },
    @{ Pattern = '\$r\(''sys\.media\.ohos_ic_public_home''\)'; Replacement = '\$r(''sys.symbol.ohos_house'')' },
    @{ Pattern = '\$r\(''sys\.media\.ohos_ic_public_community_messages''\)'; Replacement = '\$r(''sys.symbol.ohos_messages'')' },
    @{ Pattern = '\$r\(''sys\.media\.ohos_ic_public_app''\)'; Replacement = '\$r(''sys.symbol.ohos_app_badge_add'')' },
    @{ Pattern = '\$r\(''sys\.media\.ohos_ic_public_contacts''\)'; Replacement = '\$r(''sys.symbol.ohos_person'')' },
    @{ Pattern = '\$r\(''sys\.media\.ohos_ic_public_photo''\)'; Replacement = '\$r(''sys.symbol.ohos_photo'')' },
    @{ Pattern = '\$r\(''sys\.media\.ohos_ic_public_search''\)'; Replacement = '\$r(''sys.symbol.ohos_search'')' },
    @{ Pattern = '\$r\(''sys\.media\.ohos_ic_public_settings''\)'; Replacement = '\$r(''sys.symbol.ohos_settings'')' },
    @{ Pattern = '\$r\(''sys\.media\.ohos_ic_public_arrow_left''\)'; Replacement = '\$r(''sys.symbol.ohos_chevron_left'')' },
    @{ Pattern = '\$r\(''sys\.media\.ohos_ic_public_arrow_right''\)'; Replacement = '\$r(''sys.symbol.ohos_chevron_right'')' }
)

# 获取所有.ets文件
$files = Get-ChildItem -Path "d:\ophm\TravelNote\entry\src\main\ets" -Filter "*.ets" -Recurse

foreach ($file in $files) {
    $content = Get-Content -Path $file.FullName -Raw -Encoding UTF8
    $modified = $false
    
    foreach ($rep in $replacements) {
        if ($content -match [regex]::Escape($rep.Pattern.Replace('\$', '$'))) {
            $content = $content -replace [regex]::Escape($rep.Pattern.Replace('\$', '$')), $rep.Replacement.Replace('\$', '$')
            $modified = $true
        }
    }
    
    if ($modified) {
        Set-Content -Path $file.FullName -Value $content -Encoding UTF8 -NoNewline
        Write-Host "Updated: $($file.FullName)"
    }
}

Write-Host "Resource replacement completed!"
