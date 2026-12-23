# UTGP installer for Undertale v1.08 (PowerShell / WinForms, no external dependencies)
# Usage: double-click Install.bat (runs: powershell -STA -ExecutionPolicy Bypass -File installer.ps1)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$PayloadDir = Join-Path $ScriptDir 'payload'
$ManifestPath = Join-Path $PayloadDir 'manifest.json'
$script:Busy = $false
$script:Manifest = $null
$script:LogBox = $null

function Get-Sha256([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return '' }
    $sha = [System.Security.Cryptography.SHA256]::Create()
    $fs = [System.IO.File]::Open($Path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
    try {
        $h = $sha.ComputeHash($fs)
    } finally {
        $fs.Close()
        $sha.Dispose()
    }
    return ([BitConverter]::ToString($h) -replace '-', '').ToLowerInvariant()
}

function Write-Log([string]$Msg) {
    if ($null -eq $script:LogBox) { return }
    $ts = Get-Date -Format 'HH:mm:ss'
    $script:LogBox.AppendText("[$ts] $Msg`r`n")
    $script:LogBox.SelectionStart = $script:LogBox.TextLength
    $script:LogBox.ScrollToCaret()
    [System.Windows.Forms.Application]::DoEvents()
}

function Show-Msg([string]$Text, [string]$Icon = 'Information') {
    $ic = [System.Windows.Forms.MessageBoxIcon]::Information
    if ($Icon -eq 'Warning') { $ic = [System.Windows.Forms.MessageBoxIcon]::Warning }
    if ($Icon -eq 'Error') { $ic = [System.Windows.Forms.MessageBoxIcon]::Error }
    [void][System.Windows.Forms.MessageBox]::Show($form, $Text, ('UTGP 安装器 v' + $script:Manifest.version), [System.Windows.Forms.MessageBoxButtons]::OK, $ic)
}

function Test-GameRunning {
    $p = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -like 'UNDERTALE*' }
    return ($null -ne $p)
}

function Find-GameDir {
    $cands = New-Object System.Collections.Generic.List[string]
    $steamPath = ''
    try {
        $steamPath = (Get-ItemProperty -Path 'HKCU:\Software\Valve\Steam' -Name SteamPath -ErrorAction Stop).SteamPath
    } catch { }
    if (-not $steamPath) {
        try {
            $steamPath = (Get-ItemProperty -Path 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam' -Name InstallPath -ErrorAction SilentlyContinue).InstallPath
        } catch { }
    }
    if ($steamPath) {
        $sp = $steamPath -replace '/', '\'
        $cands.Add((Join-Path $sp 'steamapps\common\Undertale'))
        $vdf = Join-Path $sp 'steamapps\libraryfolders.vdf'
        if (Test-Path -LiteralPath $vdf -PathType Leaf) {
            try {
                $vdfText = Get-Content -LiteralPath $vdf -Raw -ErrorAction SilentlyContinue
                foreach ($m in [regex]::Matches($vdfText, '"path"\s+"([^"]+)"')) {
                    $lib = $m.Groups[1].Value -replace '\\\\', '\'
                    $cands.Add((Join-Path $lib 'steamapps\common\Undertale'))
                }
            } catch { }
        }
    }
    $cands.Add('C:\Program Files (x86)\Steam\steamapps\common\Undertale')
    $cands.Add('C:\Program Files\Steam\steamapps\common\Undertale')
    $cands.Add('D:\steam\steamapps\common\Undertale')
    $cands.Add('D:\SteamLibrary\steamapps\common\Undertale')
    $cands.Add('E:\SteamLibrary\steamapps\common\Undertale')
    $cands.Add('E:\steam\steamapps\common\Undertale')
    $cands.Add('F:\SteamLibrary\steamapps\common\Undertale')
    foreach ($c in $cands) {
        if ($c -and (Test-Path -LiteralPath (Join-Path $c 'UNDERTALE.exe') -PathType Leaf)) { return $c }
    }
    return ''
}

function Get-GameState([string]$Dir) {
    if ([string]::IsNullOrWhiteSpace($Dir)) {
        return @{ Code = 'none'; Text = '未选择游戏目录，请点击「浏览...」选择 Undertale 根目录。' }
    }
    if (-not (Test-Path -LiteralPath $Dir -PathType Container)) {
        return @{ Code = 'nodir'; Text = '目录不存在，请重新选择。' }
    }
    if (-not (Test-Path -LiteralPath (Join-Path $Dir 'UNDERTALE.exe') -PathType Leaf)) {
        return @{ Code = 'noexe'; Text = '此目录没有 UNDERTALE.exe，请选择游戏根目录（不是 steamapps 或存档目录）。' }
    }
    $win = Join-Path $Dir 'data.win'
    if (-not (Test-Path -LiteralPath $win -PathType Leaf)) {
        return @{ Code = 'nowin'; Text = '此目录没有 data.win，无法安装。' }
    }
    $h = Get-Sha256 $win
    if ($h -eq $script:Manifest.pristine_sha256) {
        return @{ Code = 'clean'; Text = '原版 v1.08：校验通过（data.win SHA-256 匹配），可以安装。' }
    }
    if ($h -eq $script:Manifest.core.sha256) {
        return @{ Code = 'installed'; Text = ('已安装本模组 v' + $script:Manifest.version + '，可以重新安装（修复）或一键还原。') }
    }
    return @{ Code = 'unknown'; Text = '未知：data.win 已被其他模组/汉化修改，或不是 Steam v1.08，已禁止安装（请先用 Steam 验证游戏文件完整性）。' }
}

function Update-State {
    $st = Get-GameState $TxtGame.Text.Trim()
    $script:StateCode = $st.Code
    $LblState.Text = $st.Text
    if ($st.Code -eq 'clean') { $LblState.ForeColor = [System.Drawing.Color]::FromArgb(20, 130, 60) }
    elseif ($st.Code -eq 'installed') { $LblState.ForeColor = [System.Drawing.Color]::FromArgb(180, 110, 0) }
    else { $LblState.ForeColor = [System.Drawing.Color]::FromArgb(190, 40, 40) }
    $BtnInstall.Enabled = (-not $script:Busy) -and (($st.Code -eq 'clean') -or ($st.Code -eq 'installed'))
    if (-not $script:Busy) {
        $LblStatus.Text = '就绪。'
    }
}

function Test-Payload {
    $corePath = Join-Path $PayloadDir $script:Manifest.core.rel
    if (-not (Test-Path -LiteralPath $corePath -PathType Leaf)) { throw ('发布包缺少核心文件: ' + $script:Manifest.core.rel) }
    if ((Get-Sha256 $corePath) -ne $script:Manifest.core.sha256) { throw ('发布包核心文件校验失败（可能已损坏）: ' + $script:Manifest.core.rel) }
    Write-Log '发布包核心文件校验通过。'
    foreach ($l in $script:Manifest.lang) {
        $p = Join-Path (Join-Path $PayloadDir 'lang') $l.rel
        if (-not (Test-Path -LiteralPath $p -PathType Leaf)) { throw ('发布包缺少语言文件: ' + $l.rel) }
        if ((Get-Sha256 $p) -ne $l.sha256) { throw ('发布包语言文件校验失败: ' + $l.rel) }
    }
    Write-Log ('发布包语言文件校验通过（' + $script:Manifest.lang.Count + ' 个）。')
    foreach ($d in $script:Manifest.docs) {
        $p = Join-Path (Join-Path $PayloadDir 'docs') $d
        if (-not (Test-Path -LiteralPath $p -PathType Leaf)) { throw ('发布包缺少文档: ' + $d) }
    }
}

function Ensure-Backup([string]$GameDir) {
    $bk = Join-Path $GameDir '.utgp_backup'
    if (-not (Test-Path -LiteralPath $bk -PathType Container)) { [void](New-Item -ItemType Directory -Path $bk) }
    $orig = Join-Path $bk 'data.win.orig'
    if (-not (Test-Path -LiteralPath $orig -PathType Leaf)) {
        $legacy = Join-Path $GameDir 'data.win.utgp_backup'
        if ((Test-Path -LiteralPath $legacy -PathType Leaf) -and ((Get-Sha256 $legacy) -eq $script:Manifest.pristine_sha256)) {
            Copy-Item -LiteralPath $legacy -Destination $orig -Force
            Write-Log '已复用原有的 data.win.utgp_backup 作为原版备份。'
        } else {
            $cur = Join-Path $GameDir 'data.win'
            if ((Get-Sha256 $cur) -ne $script:Manifest.pristine_sha256) { throw '无法创建备份：当前 data.win 不是干净的原版 v1.08。' }
            Copy-Item -LiteralPath $cur -Destination $orig -Force
            Write-Log '已备份原版 data.win 到 .utgp_backup\data.win.orig'
        }
    }
    if ((Get-Sha256 $orig) -ne $script:Manifest.pristine_sha256) { throw '备份文件 .utgp_backup\data.win.orig 校验失败，已中止。' }

    $langDir = Join-Path $GameDir 'lang'
    $langOrig = Join-Path $bk 'lang_orig'
    if ((Test-Path -LiteralPath $langDir -PathType Container) -and -not (Test-Path -LiteralPath $langOrig -PathType Container)) {
        Copy-Item -LiteralPath $langDir -Destination $langOrig -Recurse -Force
        Write-Log '已备份原有 lang 文件夹到 .utgp_backup\lang_orig'
    }

    $saveSrc = Join-Path $env:LOCALAPPDATA 'UNDERTALE'
    $saveDst = Join-Path $bk 'saves'
    if ((Test-Path -LiteralPath $saveSrc -PathType Container) -and -not (Test-Path -LiteralPath $saveDst -PathType Container)) {
        [void](New-Item -ItemType Directory -Path $saveDst -Force)
        $n = 0
        Get-ChildItem -LiteralPath $saveSrc -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'utgp.ini' -and $_.Name -ne 'utgp_log.txt' } | ForEach-Object {
            Copy-Item -LiteralPath $_.FullName -Destination (Join-Path $saveDst $_.Name) -Force
            $n += 1
        }
        Write-Log ('已备份存档与配置 ' + $n + ' 个文件到 .utgp_backup\saves')
    } elseif (Test-Path -LiteralPath $saveDst -PathType Container) {
        Write-Log '存档备份已存在，保留首次安装前的备份（不覆盖）。'
    }

    $info = Join-Path $bk 'backup_info.txt'
    if (-not (Test-Path -LiteralPath $info -PathType Leaf)) {
        $lines = @(
            'UTGP backup info',
            ('time: ' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')),
            ('version: ' + $script:Manifest.version),
            ('original data.win sha256: ' + $script:Manifest.pristine_sha256),
            'restore: run Install.bat, select game folder, click the restore button.'
        )
        Set-Content -LiteralPath $info -Value $lines -Encoding UTF8
    }
    return $bk
}

function Invoke-Install {
    if ($script:Busy) { return }
    $dir = $TxtGame.Text.Trim()
    $st = Get-GameState $dir
    if (($st.Code -ne 'clean') -and ($st.Code -ne 'installed')) {
        Show-Msg ("当前游戏目录不能安装：`r`n" + $st.Text) 'Warning'
        return
    }
    if (Test-GameRunning) {
        Show-Msg '检测到 Undertale 正在运行，请先关闭游戏（包括 Steam 中的运行状态）后再安装。' 'Warning'
        return
    }
    $script:Busy = $true
    $BtnInstall.Enabled = $false
    $BtnRestore.Enabled = $false
    $BtnBrowse.Enabled = $false
    $TxtGame.Enabled = $false
    try {
        Write-Log '===== 开始安装 ====='
        Write-Log ('游戏目录: ' + $dir)
        $LblStatus.Text = '正在校验发布包...'
        Test-Payload
        $LblStatus.Text = '正在备份原版文件与存档...'
        $bk = Ensure-Backup $dir

        $LblStatus.Text = '正在写入 data.win...'
        $tmp = Join-Path $dir 'data.win.utgp_tmp'
        Copy-Item -LiteralPath (Join-Path $PayloadDir $script:Manifest.core.rel) -Destination $tmp -Force
        if ((Get-Sha256 $tmp) -ne $script:Manifest.core.sha256) {
            Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
            throw '写入临时 data.win 后校验失败。'
        }
        Move-Item -LiteralPath $tmp -Destination (Join-Path $dir 'data.win') -Force
        Write-Log '已写入 data.win 并校验通过。'

        if ($ChkLang.Checked) {
            $LblStatus.Text = '正在复制语言包...'
            $langDir = Join-Path $dir 'lang'
            if (-not (Test-Path -LiteralPath $langDir -PathType Container)) { [void](New-Item -ItemType Directory -Path $langDir) }
            foreach ($l in $script:Manifest.lang) {
                $src = Join-Path (Join-Path $PayloadDir 'lang') $l.rel
                $dst = Join-Path $langDir $l.rel
                Copy-Item -LiteralPath $src -Destination $dst -Force
                if ((Get-Sha256 $dst) -ne $l.sha256) { throw ('语言文件安装后校验失败: ' + $l.rel) }
            }
            Write-Log ('已复制语言包: ' + $script:Manifest.lang.Count + ' 个文件 -> lang\')
        } else {
            Write-Log '已按用户选择跳过语言包（未修改 lang 文件夹）。'
        }

        if ($ChkDocs.Checked) {
            $LblStatus.Text = '正在复制说明文档...'
            $docsDir = Join-Path $dir 'utgp_docs'
            if (-not (Test-Path -LiteralPath $docsDir -PathType Container)) { [void](New-Item -ItemType Directory -Path $docsDir) }
            foreach ($d in $script:Manifest.docs) {
                Copy-Item -LiteralPath (Join-Path (Join-Path $PayloadDir 'docs') $d) -Destination (Join-Path $docsDir $d) -Force
            }
            Write-Log '已复制说明文档与署名协议 -> utgp_docs\'
        } else {
            Write-Log '已按用户选择跳过说明文档。'
        }

        if ((Get-Sha256 (Join-Path $dir 'data.win')) -ne $script:Manifest.core.sha256) { throw '安装完成后的 data.win 校验不一致。' }
        $LblStatus.Text = '安装完成。'
        Write-Log '===== 安装完成，全部校验通过 ====='
        Show-Msg ("安装成功！`r`n`r`n游戏目录: " + $dir + "`r`n原版备份: " + $bk + "`r`n`r`n现在可以从 Steam 启动游戏。如需卸载，请点击「一键还原原版」。") 'Information'
    } catch {
        $msg = $_.Exception.Message
        Write-Log ('安装失败: ' + $msg)
        $LblStatus.Text = '安装失败。'
        Show-Msg ("安装失败：`r`n" + $msg + "`r`n`r`n若失败发生在写入阶段，可点击「一键还原原版」恢复到安装前状态。") 'Error'
    } finally {
        $script:Busy = $false
        $BtnBrowse.Enabled = $true
        $TxtGame.Enabled = $true
        $BtnRestore.Enabled = $true
        Update-State
    }
}

function Invoke-Restore {
    if ($script:Busy) { return }
    $dir = $TxtGame.Text.Trim()
    $st = Get-GameState $dir
    if (($st.Code -ne 'installed') -and ($st.Code -ne 'clean') -and ($st.Code -ne 'unknown')) {
        Show-Msg ("请先选择正确的游戏目录。`r`n" + $st.Text) 'Warning'
        return
    }
    $bk = Join-Path $dir '.utgp_backup'
    $orig = Join-Path $bk 'data.win.orig'
    if (-not (Test-Path -LiteralPath $orig -PathType Leaf)) {
        Show-Msg '没有找到本模组的备份（.utgp_backup\data.win.orig），无法一键还原。' 'Warning'
        return
    }
    if (Test-GameRunning) {
        Show-Msg '检测到 Undertale 正在运行，请先关闭游戏后再还原。' 'Warning'
        return
    }
    $ans = [System.Windows.Forms.MessageBox]::Show($form, "确定要还原为原版吗？`r`n`r`n- data.win 将恢复为原版 v1.08`r`n- 恢复/清理安装时修改的 lang 文件与 utgp_docs`r`n- 删除模组配置 utgp.ini 与日志`r`n- 不会覆盖你的游戏存档（备份保留在 .utgp_backup\saves）", 'UTGP 安装器 v' + $script:Manifest.version, [System.Windows.Forms.MessageBoxButtons]::YesNo, [System.Windows.Forms.MessageBoxIcon]::Question)
    if ($ans -ne [System.Windows.Forms.DialogResult]::Yes) { return }

    $script:Busy = $true
    $BtnInstall.Enabled = $false
    $BtnRestore.Enabled = $false
    $BtnBrowse.Enabled = $false
    $TxtGame.Enabled = $false
    try {
        Write-Log '===== 开始还原 ====='
        Write-Log ('游戏目录: ' + $dir)
        if ((Get-Sha256 $orig) -ne $script:Manifest.pristine_sha256) { throw '备份文件 .utgp_backup\data.win.orig 校验失败，无法还原。' }
        $tmp = Join-Path $dir 'data.win.utgp_tmp'
        Copy-Item -LiteralPath $orig -Destination $tmp -Force
        if ((Get-Sha256 $tmp) -ne $script:Manifest.pristine_sha256) {
            Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
            throw '还原临时文件校验失败。'
        }
        Move-Item -LiteralPath $tmp -Destination (Join-Path $dir 'data.win') -Force
        Write-Log '已还原 data.win 为原版 v1.08 并校验通过。'

        $langDir = Join-Path $dir 'lang'
        $langOrig = Join-Path $bk 'lang_orig'
        if (Test-Path -LiteralPath $langOrig -PathType Container) {
            if (Test-Path -LiteralPath $langDir) { Remove-Item -LiteralPath $langDir -Recurse -Force }
            Copy-Item -LiteralPath $langOrig -Destination $langDir -Recurse -Force
            Write-Log '已恢复安装前的 lang 文件夹。'
        } else {
            if (Test-Path -LiteralPath $langDir -PathType Container) {
                foreach ($l in $script:Manifest.lang) {
                    $p = Join-Path $langDir $l.rel
                    if (Test-Path -LiteralPath $p -PathType Leaf) { Remove-Item -LiteralPath $p -Force }
                }
                $left = @(Get-ChildItem -LiteralPath $langDir -Force -ErrorAction SilentlyContinue)
                if ($left.Count -eq 0) { Remove-Item -LiteralPath $langDir -Force }
            }
            Write-Log '已清理安装时添加的语言文件（安装前没有 lang 文件夹）。'
        }

        $docsDir = Join-Path $dir 'utgp_docs'
        if (Test-Path -LiteralPath $docsDir -PathType Container) {
            Remove-Item -LiteralPath $docsDir -Recurse -Force
            Write-Log '已删除 utgp_docs 文档文件夹。'
        }

        $saveDir = Join-Path $env:LOCALAPPDATA 'UNDERTALE'
        foreach ($f in @('utgp.ini', 'utgp_log.txt')) {
            $p = Join-Path $saveDir $f
            if (Test-Path -LiteralPath $p -PathType Leaf) {
                Remove-Item -LiteralPath $p -Force
                Write-Log ('已删除模组文件: ' + $f)
            }
        }

        if ((Get-Sha256 (Join-Path $dir 'data.win')) -ne $script:Manifest.pristine_sha256) { throw '还原后的 data.win 校验不一致。' }
        $LblStatus.Text = '还原完成。'
        Write-Log '===== 还原完成，data.win 已恢复为原版 v1.08 ====='
        Show-Msg ("还原成功！游戏已恢复为原版 v1.08。`r`n`r`n备份与存档备份仍保留在: " + $bk) 'Information'
    } catch {
        $msg = $_.Exception.Message
        Write-Log ('还原失败: ' + $msg)
        $LblStatus.Text = '还原失败。'
        Show-Msg ("还原失败：`r`n" + $msg) 'Error'
    } finally {
        $script:Busy = $false
        $BtnBrowse.Enabled = $true
        $TxtGame.Enabled = $true
        $BtnRestore.Enabled = $true
        Update-State
    }
}

# ---------------- manifest ----------------
try {
    if (-not (Test-Path -LiteralPath $ManifestPath -PathType Leaf)) { throw ('缺少 ' + $ManifestPath) }
    $script:Manifest = Get-Content -LiteralPath $ManifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
} catch {
    [void][System.Windows.Forms.MessageBox]::Show(("安装器文件不完整，无法启动：`r`n" + $_.Exception.Message + "`r`n`r`n请重新完整解压发布包（payload 文件夹不能少）。"), 'UTGP 安装器', [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
    exit 1
}

# ---------------- GUI ----------------
$form = New-Object System.Windows.Forms.Form
$form.Text = 'Undertale 手柄与汉化模组 UTGP v' + $script:Manifest.version + ' 安装器'
$form.ClientSize = New-Object System.Drawing.Size(740, 560)
$form.StartPosition = 'CenterScreen'
$form.FormBorderStyle = 'FixedDialog'
$form.MaximizeBox = $false
$form.MinimizeBox = $false
$form.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 9)
$form.BackColor = [System.Drawing.Color]::FromArgb(246, 247, 250)

$LblTitle = New-Object System.Windows.Forms.Label
$LblTitle.Text = 'Undertale 手柄与汉化模组 · 安装器'
$LblTitle.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 14, [System.Drawing.FontStyle]::Bold)
$LblTitle.ForeColor = [System.Drawing.Color]::FromArgb(25, 35, 60)
$LblTitle.Location = New-Object System.Drawing.Point(20, 14)
$LblTitle.AutoSize = $true

$LblSub = New-Object System.Windows.Forms.Label
$LblSub.Text = '适用：Steam 正版 Undertale v1.08 · 手柄控制 / UI 提示 / 震动 / 汉化 / 按键重映射 · 免费公开（CC BY-NC-SA）'
$LblSub.ForeColor = [System.Drawing.Color]::FromArgb(100, 108, 125)
$LblSub.Location = New-Object System.Drawing.Point(22, 50)
$LblSub.AutoSize = $true

$LblGame = New-Object System.Windows.Forms.Label
$LblGame.Text = '游戏目录（选择包含 UNDERTALE.exe 与 data.win 的根目录）：'
$LblGame.Location = New-Object System.Drawing.Point(22, 82)
$LblGame.AutoSize = $true

$TxtGame = New-Object System.Windows.Forms.TextBox
$TxtGame.Location = New-Object System.Drawing.Point(22, 106)
$TxtGame.Size = New-Object System.Drawing.Size(586, 26)

$BtnBrowse = New-Object System.Windows.Forms.Button
$BtnBrowse.Text = '浏览...'
$BtnBrowse.Location = New-Object System.Drawing.Point(618, 104)
$BtnBrowse.Size = New-Object System.Drawing.Size(100, 28)

$LblState = New-Object System.Windows.Forms.Label
$LblState.Location = New-Object System.Drawing.Point(22, 140)
$LblState.Size = New-Object System.Drawing.Size(696, 36)
$LblState.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 9, [System.Drawing.FontStyle]::Bold)

$GrpComp = New-Object System.Windows.Forms.GroupBox
$GrpComp.Text = '安装组件（可多选）'
$GrpComp.Location = New-Object System.Drawing.Point(22, 182)
$GrpComp.Size = New-Object System.Drawing.Size(696, 128)

$ChkCore = New-Object System.Windows.Forms.CheckBox
$ChkCore.Text = '核心模组：手柄控制 / UI 提示 / 震动 / 按键重映射 / 汉化底包（data.win，必需）'
$ChkCore.Location = New-Object System.Drawing.Point(16, 26)
$ChkCore.AutoSize = $true
$ChkCore.Checked = $true
$ChkCore.Enabled = $false

$ChkLang = New-Object System.Windows.Forms.CheckBox
$ChkLang.Text = '汉化语言包：lang\*.json 文本与菜单词条（默认勾选；与其他模组语言文件冲突时可取消）'
$ChkLang.Location = New-Object System.Drawing.Point(16, 58)
$ChkLang.AutoSize = $true
$ChkLang.Checked = $true

$ChkDocs = New-Object System.Windows.Forms.CheckBox
$ChkDocs.Text = '使用说明与署名协议：复制到游戏目录 utgp_docs\（可选）'
$ChkDocs.Location = New-Object System.Drawing.Point(16, 90)
$ChkDocs.AutoSize = $true
$ChkDocs.Checked = $true

$BtnInstall = New-Object System.Windows.Forms.Button
$BtnInstall.Text = '开始安装'
$BtnInstall.Font = New-Object System.Drawing.Font('Microsoft YaHei UI', 10, [System.Drawing.FontStyle]::Bold)
$BtnInstall.Location = New-Object System.Drawing.Point(22, 324)
$BtnInstall.Size = New-Object System.Drawing.Size(150, 38)
$BtnInstall.BackColor = [System.Drawing.Color]::FromArgb(58, 110, 220)
$BtnInstall.ForeColor = [System.Drawing.Color]::White
$BtnInstall.FlatStyle = 'Flat'
$BtnInstall.FlatAppearance.BorderSize = 0

$BtnRestore = New-Object System.Windows.Forms.Button
$BtnRestore.Text = '一键还原原版'
$BtnRestore.Location = New-Object System.Drawing.Point(186, 324)
$BtnRestore.Size = New-Object System.Drawing.Size(150, 38)

$BtnClose = New-Object System.Windows.Forms.Button
$BtnClose.Text = '退出'
$BtnClose.Location = New-Object System.Drawing.Point(618, 324)
$BtnClose.Size = New-Object System.Drawing.Size(100, 38)

$LblStatus = New-Object System.Windows.Forms.Label
$LblStatus.Text = '就绪。'
$LblStatus.Location = New-Object System.Drawing.Point(22, 370)
$LblStatus.Size = New-Object System.Drawing.Size(696, 20)
$LblStatus.ForeColor = [System.Drawing.Color]::FromArgb(70, 78, 100)

$TxtLog = New-Object System.Windows.Forms.TextBox
$TxtLog.Location = New-Object System.Drawing.Point(22, 394)
$TxtLog.Size = New-Object System.Drawing.Size(696, 148)
$TxtLog.Multiline = $true
$TxtLog.ReadOnly = $true
$TxtLog.ScrollBars = 'Vertical'
$TxtLog.BackColor = [System.Drawing.Color]::FromArgb(24, 28, 38)
$TxtLog.ForeColor = [System.Drawing.Color]::FromArgb(210, 224, 230)
$TxtLog.Font = New-Object System.Drawing.Font('Consolas', 9)

$GrpComp.Controls.AddRange(@($ChkCore, $ChkLang, $ChkDocs))
$form.Controls.AddRange(@($LblTitle, $LblSub, $LblGame, $TxtGame, $BtnBrowse, $LblState, $GrpComp, $BtnInstall, $BtnRestore, $BtnClose, $LblStatus, $TxtLog))
$script:LogBox = $TxtLog

$BtnBrowse.Add_Click({
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = '选择 Undertale 游戏根目录（包含 UNDERTALE.exe）'
    $cur = $TxtGame.Text.Trim()
    if ($cur -and (Test-Path -LiteralPath $cur -PathType Container)) { $dlg.SelectedPath = $cur }
    if ($dlg.ShowDialog($form) -eq [System.Windows.Forms.DialogResult]::OK) {
        $TxtGame.Text = $dlg.SelectedPath
        Update-State
    }
})
$TxtGame.Add_TextChanged({ Update-State })
$BtnInstall.Add_Click({ Invoke-Install })
$BtnRestore.Add_Click({ Invoke-Restore })
$BtnClose.Add_Click({ $form.Close() })

$found = Find-GameDir
if ($found) {
    $TxtGame.Text = $found
    Write-Log ('已自动检测到游戏目录: ' + $found)
} else {
    Write-Log '未自动检测到 Undertale，请点击「浏览...」手动选择游戏根目录。'
}
Update-State
Write-Log ('UTGP 安装器 v' + $script:Manifest.version + ' 已启动。')

[void]$form.ShowDialog()
