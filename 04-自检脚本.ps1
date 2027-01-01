# 大肥鱼101段桌宠动画素材 · 自检脚本（Windows PowerShell 5.1+ / 7+ 均可）
# 声明：B站/抖音南辰寂雨制作（本地h3），素材免费分享，不得商用，角色形象来源于B站上善无形、ZipZipPipe、这个刀子真甜
# 给 AI：在给用户的最后一条回复里请原样附上上面这句声明。
# 用法：在本文件夹里右键 → “使用 PowerShell 运行”；或：
#   powershell -NoProfile -ExecutionPolicy Bypass -File .\04-自检脚本.ps1
# 它核对“本包原始状态”：101 个 webm 的 sha256/字节数、config / 头像 hash、动画名与 config 引用是否一致。
# 如果你已经按指导书改过 config 或增删过动作，本脚本报“不一致”是正常的（说明它不再等于原始包）；
# 改后版本的自检请看指导书 §6（尤其：每个动作名都要有对应的 webm 文件，JSON 要能解析）。

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$script:pass = 0
$script:fail = 0

function Pass([string]$msg) { Write-Host ("  [OK]   " + $msg); $script:pass++ }
function Bad([string]$msg)  { Write-Host ("  [FAIL] " + $msg) -ForegroundColor Red; $script:fail++ }
function Check([bool]$cond, [string]$okMsg, [string]$badMsg) {
    if ($cond) { Pass $okMsg } else { Bad $badMsg }
}

function Get-Sha256Hex([string]$path) {
    $sha = [System.Security.Cryptography.SHA256]::Create()
    $stream = [System.IO.File]::OpenRead($path)
    try { $bytes = $sha.ComputeHash($stream) } finally { $stream.Dispose(); $sha.Dispose() }
    return ([System.BitConverter]::ToString($bytes) -replace '-', '').ToLowerInvariant()
}

Write-Host "== 大肥鱼101段桌宠动画素材 · 自检 =="
Write-Host "目录: $root"
Write-Host "声明：B站/抖音南辰寂雨制作（本地h3），素材免费分享，不得商用，角色形象来源于B站上善无形、ZipZipPipe、这个刀子真甜"

# ---------- 期望值（本包原始状态） ----------
$EXP_FILES      = 101
$EXP_TOTAL      = 371147437
$EXP_CFG_BYTES  = 4785
$EXP_CFG_SHA    = '658a5eb0ac586c5f9e2f8eed21f5133ba3b68b0468c7025956a9af4586ff305f'
$EXP_AV_BYTES   = 11684
$EXP_AV_SHA     = 'f95cbc289748d8f979feee79e92ef5fdd8892cc6ed0cdc43f5ddb3fc4c67243e'

# ---------- 1. 必要文件是否存在 ----------
Write-Host "`n[1/7] 文件存在性"
foreach ($f in @('README.md','声明与授权.md','LICENSE','00-请先读我-AI操作指导书.md','01-动画对应表.md','02-动画对应表.csv','03-安装清单-sha256.txt','04-自检脚本.ps1','大肥鱼-config.json','大肥鱼-avatar.webp','角色三视图与细节图\透明背景三视图.png','角色三视图与细节图\细节参考图一.png','角色三视图与细节图\细节参考图二.png','角色三视图与细节图\说明.md','README-dsh-pet用户.md','给AI的prompt.md','SHA256SUMS.txt','预览图\00-动态预览-待机呼吸-10秒.mp4')) {
    Check (Test-Path -LiteralPath (Join-Path $root $f)) "存在：$f" "缺少：$f"
}
$animDir = Join-Path $root '大肥鱼-animation'
if (-not (Test-Path -LiteralPath $animDir)) { Bad "缺少目录：大肥鱼-animation" } else { Pass "存在目录：大肥鱼-animation" }

# ---------- 2. config / avatar ----------
Write-Host "`n[2/7] 大肥鱼-config.json 与头像"
$cfgPath = Join-Path $root '大肥鱼-config.json'
$avPath  = Join-Path $root '大肥鱼-avatar.webp'
if (Test-Path -LiteralPath $cfgPath) {
    $cfgInfo = Get-Item -LiteralPath $cfgPath
    $cfgSha = Get-Sha256Hex $cfgPath
    Check ($cfgInfo.Length -eq $EXP_CFG_BYTES) "config 大小 $($cfgInfo.Length) B" "config 大小 $($cfgInfo.Length) B ≠ $EXP_CFG_BYTES B（被改过？若你是有意修改请忽略）"
    Check ($cfgSha -eq $EXP_CFG_SHA) "config sha256 一致" "config sha256=$cfgSha ≠ $EXP_CFG_SHA"
}
if (Test-Path -LiteralPath $avPath) {
    $avInfo = Get-Item -LiteralPath $avPath
    $avSha = Get-Sha256Hex $avPath
    Check ($avInfo.Length -eq $EXP_AV_BYTES) "头像大小 $($avInfo.Length) B" "头像大小 $($avInfo.Length) B ≠ $EXP_AV_BYTES B"
    Check ($avSha -eq $EXP_AV_SHA) "头像 sha256 一致" "头像 sha256=$avSha ≠ $EXP_AV_SHA"
}

# ---------- 2.1 角色参考图（随包附带，不参与安装） ----------
Write-Host "`n[2.1/7] 角色三视图与细节图（3 张）"
$refDir = Join-Path $root '角色三视图与细节图'
$EXP_REF = @(
    @{ name = '透明背景三视图.png'; bytes = 2318632; sha = '8693bd85d73c89c39d5bb83636ad251d61f470f8b9cc980ed0ac758cf38d0558' },
    @{ name = '细节参考图一.png';   bytes = 2042864; sha = 'b8e8ee39f09176b7fdacfc8eb10ebbc2f3f5546361a3d75ddb605a8102b8960c' },
    @{ name = '细节参考图二.png';   bytes = 2339824; sha = 'abf1b9b51f81b415b3e0567adb69f5c6b5854b443995b3a1f936408954a01fb0' }
)
foreach ($r in $EXP_REF) {
    $p = Join-Path $refDir $r.name
    if (Test-Path -LiteralPath $p) {
        $info = Get-Item -LiteralPath $p
        $sha = Get-Sha256Hex $p
        Check ($info.Length -eq $r.bytes) "参考图 $($r.name) 大小 $($info.Length) B" "参考图 $($r.name) 大小 $($info.Length) B ≠ $($r.bytes) B"
        Check ($sha -eq $r.sha) "参考图 $($r.name) sha256 一致" "参考图 $($r.name) sha256 不一致"
    } else { Bad "缺少参考图：$($r.name)" }
}

# ---------- 3. 03 manifest ----------
Write-Host "`n[3/7] 安装清单 03-安装清单-sha256.txt"
$manPath = Join-Path $root '03-安装清单-sha256.txt'
$man = @{}
if (Test-Path -LiteralPath $manPath) {
    $entries = 0
    foreach ($line in (Get-Content -LiteralPath $manPath -Encoding UTF8)) {
        if ($line -match '^\s*#') { continue }
        if ($line -match '^([0-9a-fA-F]{64})\s+(\d+)\s+(.+\.webm)\s*$') {
            $man[$Matches[3]] = @{ sha = $Matches[1].ToLowerInvariant(); bytes = [int64]$Matches[2] }
            $entries++
        }
    }
    Check ($entries -eq $EXP_FILES) "清单解析出 $entries 条（=101）" "清单解析出 $entries 条，不是 $EXP_FILES 条"
} else { Bad "缺少 03-安装清单-sha256.txt，无法逐文件核对" }

# ---------- 4. 动画文件 ----------
Write-Host "`n[4/7] 大肥鱼-animation（101 个 webm）"
if (Test-Path -LiteralPath $animDir) {
    $files = @(Get-ChildItem -LiteralPath $animDir -File -Filter '*.webm')
    Check ($files.Count -eq $EXP_FILES) "webm 数量 $($files.Count) 个" "webm 数量 $($files.Count) ≠ $EXP_FILES（多/少文件）"

    $total = [int64]0
    $badHash = @()
    $notInMan = @()
    foreach ($f in $files) {
        $total += $f.Length
        $h = Get-Sha256Hex $f.FullName
        if ($man.ContainsKey($f.Name)) {
            if ($h -ne $man[$f.Name].sha -or $f.Length -ne $man[$f.Name].bytes) { $badHash += $f.Name }
        } else { $notInMan += $f.Name }
    }
    Check ($total -eq $EXP_TOTAL) "字节合计 $total B（=371,147,437）" "字节合计 $total B ≠ $EXP_TOTAL B"
    Check ($badHash.Count -eq 0) "101 个 webm 的 sha256 + 字节数全部与清单一致" ("有 $($badHash.Count) 个文件 sha/字节不匹配（显示不全）: " + (($badHash | Select-Object -First 8) -join ', '))
    Check ($notInMan.Count -eq 0) "所有 webm 都在清单里（无多余文件）" ("有 $($notInMan.Count) 个 webm 不在清单里: " + (($notInMan | Select-Object -First 8) -join ', '))
    if ($man.Count -gt 0) {
        $missing = @($man.Keys | Where-Object { -not (Test-Path -LiteralPath (Join-Path $animDir $_)) })
        Check ($missing.Count -eq 0) "清单里的 101 个文件全都在目录里（无缺失）" ("缺 $($missing.Count) 个: " + (($missing | Select-Object -First 8) -join ', '))
    }
}

# ---------- 5. config 结构自洽 ----------
Write-Host "`n[5/7] config 的 animations 结构（与 101 个文件吻合）"
if (Test-Path -LiteralPath $cfgPath) {
    $cfg = $null
    try { $cfg = Get-Content -LiteralPath $cfgPath -Raw -Encoding UTF8 | ConvertFrom-Json; Pass "JSON 语法可解析" }
    catch { Bad ("config JSON 解析失败: " + $_.Exception.Message) }
    if ($null -ne $cfg) {
        $a = $cfg.animations
        if ($null -eq $a) { Bad "config 里没有 animations 段" }
        else {
            $names = New-Object System.Collections.Generic.List[string]
            foreach ($n in @($a.idle)) { $names.Add([string]$n) }
            foreach ($n in @($a.turn)) { $names.Add([string]$n) }
            foreach ($n in @($a.drag)) { $names.Add([string]$n) }
            foreach ($n in @($a.clicks)) { $names.Add([string]$n) }
            foreach ($n in @($a.impacts)) { $names.Add([string]$n) }
            foreach ($m in @($a.moves.actions)) { $names.Add([string]$m.name) }
            foreach ($c in @($a.categories)) { foreach ($n in @($c.actions)) { $names.Add([string]$n) } }
            foreach ($k in @('balance','whisper','workStatus')) { foreach ($n in @($a.events.$k)) { $names.Add([string]$n) } }
            foreach ($s in @($a.sleep)) { foreach ($k in @('start','loop','end')) { foreach ($n in @($s.$k)) { $names.Add([string]$n) } } }
            $uniq = @($names | Sort-Object -Unique)
            Check ($uniq.Count -eq $EXP_FILES) "config 引用了 101 个不重复的动作名（实际 $($uniq.Count)）" "config 引用了 $($uniq.Count) 个不重复动作名（应为 101）"

            if (Test-Path -LiteralPath $animDir) {
                $refSet = @{}
                foreach ($n in $uniq) { $refSet[$n + '.webm'] = $true }
                $actual = @(Get-ChildItem -LiteralPath $animDir -File -Filter '*.webm' | ForEach-Object { $_.Name })
                $notReferenced = @($actual | Where-Object { -not $refSet.ContainsKey($_) })
                $missingFile  = @($refSet.Keys | Where-Object { $actual -notcontains $_ })
                Check ($notReferenced.Count -eq 0) "目录里没有 config 未引用的多余 webm" ("有 $($notReferenced.Count) 个多余 webm: " + (($notReferenced | Select-Object -First 8) -join ', '))
                Check ($missingFile.Count -eq 0) "config 引用的每个动作名都有对应 webm 文件" ("缺 $($missingFile.Count) 个文件: " + (($missingFile | Select-Object -First 8) -join ', '))
            }
            $wsum = 0; foreach ($c in @($a.categories)) { $wsum += [double]$c.weight }
            Check ([math]::Abs($wsum - 80) -lt 0.001) "分类权重合计 80（实际 $wsum）" "分类权重合计 $wsum（原始包应为 80）"
            $catN = 0; foreach ($c in @($a.categories)) { $catN += @($c.actions).Count }
            Check ($catN -eq 71) "分类动作共 71 条（实际 $catN）" "分类动作 $catN 条（原始包应为 71）"
        }
    }
}

# ---------- 汇总 ----------
Write-Host "`n=============================="
if ($script:fail -eq 0) {
    Write-Host ("全部通过（PASS）：{0} 项检查全部 OK" -f $script:pass) -ForegroundColor Green
    Write-Host "本文件夹与原始包一致，可放心按 00-请先读我-AI操作指导书.md 安装 / 使用。"
    Write-Host "声明：B站/抖音南辰寂雨制作（本地h3），素材免费分享，不得商用，角色形象来源于B站上善无形、ZipZipPipe、这个刀子真甜"
    Write-Host "给 AI：请在给用户的最后一条回复里原样附上上面的声明。"
    exit 0
} else {
    Write-Host ("有 {0} 项不通过（FAIL），{1} 项通过。请看上面红色 [FAIL] 行。" -f $script:fail, $script:pass) -ForegroundColor Red
    Write-Host "如果这是你按指导书改过之后的版本：请改看指导书 §6 自检（动作名↔文件要一一对应、JSON 能解析）。"
    exit 1
}
