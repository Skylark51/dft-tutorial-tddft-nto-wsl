param([string]$LessonFolder, [switch]$ResolveOnly)
$ErrorActionPreference = 'Stop'
$utf8 = [Text.UTF8Encoding]::new($false)
[Console]::InputEncoding = $utf8
[Console]::OutputEncoding = $utf8
$OutputEncoding = $utf8
$workingFolder = (Get-Location).ProviderPath
$bootstrap = 'https://raw.githubusercontent.com/Skylark51/dft-tutorial-tddft-nto-wsl/de122683fb4e0834c9022397162a813b03ffe7f5/start-pka-bde.sh'

& wsl.exe -d Ubuntu --exec true
if ($LASTEXITCODE -ne 0) { throw 'Ubuntu WSL을 시작할 수 없습니다.' }
$linuxHome = ((& wsl.exe -d Ubuntu --exec printenv HOME) -join '').Trim()

function Resolve-LessonFolder([string]$Name) {
    $nameText = $Name.Trim().Trim('"')
    if (!$nameText) { return $workingFolder }
    # Literal paths keep Korean, spaces and shell punctuation as folder text.
    $explicitLinux = $nameText.StartsWith('/') -or $nameText.StartsWith('~/') -or $nameText -eq '~'
    $windowsCandidates = @()
    if (!$explicitLinux) { $windowsCandidates = @($nameText) }
    if (!$explicitLinux -and ![IO.Path]::IsPathRooted($nameText)) {
        $windowsCandidates += Join-Path $workingFolder $nameText
        $windowsCandidates += Join-Path $env:USERPROFILE $nameText
    }
    foreach ($candidate in $windowsCandidates | Select-Object -Unique) {
        if (Test-Path -LiteralPath $candidate -PathType Container -ErrorAction SilentlyContinue) {
            return (Get-Item -LiteralPath $candidate).FullName
        }
    }
    $linuxName = $nameText.Replace('\','/')
    if ($linuxName -eq '~') { $linuxCandidates = @($linuxHome) }
    elseif ($linuxName.StartsWith('~/')) { $linuxCandidates = @($linuxHome + $linuxName.Substring(1)) }
    elseif ($linuxName.StartsWith('/')) { $linuxCandidates = @($linuxName) }
    else { $linuxCandidates = @($linuxHome+'/'+$linuxName, '/home/'+$linuxName) }
    foreach ($candidate in $linuxCandidates | Select-Object -Unique) {
        & wsl.exe -d Ubuntu --exec test -d $candidate
        if ($LASTEXITCODE -eq 0) { return $candidate }
    }
    return $null
}

Write-Host 'pKa / BDE 실습 — 기존 폴더 선택'
Write-Host '한글 폴더명, Windows 전체 경로 또는 WSL 경로를 입력합니다.'
Write-Host ('예: 이영섭, "C:\연구 자료", ~/DFT_Tutorial')
Write-Host 'Enter: 현재 폴더 사용 / exit: 취소'
while ($true) {
    if (!$PSBoundParameters.ContainsKey('LessonFolder')) {
        $LessonFolder = Read-Host ('실습 폴더 ['+$workingFolder+']')
    }
    if ($LessonFolder.Trim() -eq 'exit') { exit 0 }
    $selected = Resolve-LessonFolder $LessonFolder
    if ($selected) { break }
    Write-Host ('기존 폴더를 찾지 못했습니다: '+$LessonFolder) -ForegroundColor Yellow
    $existing = @(Get-ChildItem -LiteralPath $workingFolder -Directory -ErrorAction SilentlyContinue | Where-Object { !$_.Name.StartsWith('.') } | Select-Object -First 30 -ExpandProperty Name)
    if ($existing.Count) { Write-Host ('현재 위치의 폴더: '+($existing -join ', ')) }
    Write-Host '폴더명이나 전체 경로를 다시 입력하십시오.'
    $PSBoundParameters.Remove('LessonFolder') | Out-Null
}
Write-Host ('선택한 실습 폴더: '+$selected)
if ($ResolveOnly) {
    [pscustomobject]@{folder=$selected; exists=$true} | ConvertTo-Json -Compress
    exit 0
}
& wsl.exe -d Ubuntu --cd $selected --exec bash -c 'test -f ./g16 && test -f ./pka-bde-reference.json && test -f ./start.sh'
$installed = $LASTEXITCODE -eq 0
if ($installed) {
    $hashLines = @(& wsl.exe -d Ubuntu --cd $selected --exec sha256sum -- g16 pka-bde-reference.json)
    $installed = $LASTEXITCODE -eq 0 -and $hashLines.Count -eq 2 -and
        $hashLines[0].StartsWith('519ac1f96788bc59e80255814290189036685e6438f66ccaaa9d7fef52baaf2a ') -and
        $hashLines[1].StartsWith('ae3692489878b00da331298cdbaf0721f9d493eb2011d9e54e6780ab2bace949 ')
}
if ($installed) {
    & wsl.exe -d Ubuntu --cd $selected --exec python3 -B -c "import base64;exec(base64.b64decode('aW1wb3J0IGpzb24scmUKZnJvbSBwYXRobGliIGltcG9ydCBQYXRoCm09anNvbi5sb2FkcyhQYXRoKCdwa2EtYmRlLXJlZmVyZW5jZS5qc29uJykucmVhZF90ZXh0KGVuY29kaW5nPSd1dGY4JykpCmFzc2VydCBsZW4obVsnam9icyddKT09MjIKY3JlYXRlZD0wCmZvciBqb2IsaW5mbyBpbiBtWydqb2JzJ10uaXRlbXMoKToKIGFzc2VydCByZS5mdWxsbWF0Y2gocidbQS1aYS16MC05LV0rJyxqb2IpLGpvYgogcD1QYXRoKGpvYisnLmlucCcpCiBpZiBwLmV4aXN0cygpIG9yIHAuaXNfc3ltbGluaygpOmNvbnRpbnVlCiB3aXRoIHAub3BlbigneCcsZW5jb2Rpbmc9J3V0ZjgnLG5ld2xpbmU9J1xuJykgYXMgZjpmLndyaXRlKGluZm9bJ2lucHV0J10pCiBjcmVhdGVkKz0xCnByaW50KCdQcmVwYXJlZCBpbnB1dHM6IDIyOyBtaXNzaW5nIGlucHV0cyBhZGRlZDonLGNyZWF0ZWQpCgpwPVBhdGgoJ3N0YXJ0LnNoJykKb2xkPSfsnoXroKUg7J6R7ISxOiB2aSBwaGVub2wtb3B0LmlucCAoaSDihpIg7KeB7KCRIOyeheugpSDihpIgRXNjIOKGkiA6d3EpJwpuZXc9J+ykgOu5hOuQnCDsnoXroKUg7ZmV7J24OiB2aSBwaGVub2wtb3B0LmlucCAoOnHroZwg7KKF66OMKScKZGF0YT1wLnJlYWRfYnl0ZXMoKQppZiBvbGQuZW5jb2RlKCkgaW4gZGF0YTpwLndyaXRlX2J5dGVzKGRhdGEucmVwbGFjZShvbGQuZW5jb2RlKCksbmV3LmVuY29kZSgpKSkK'))"
    if ($LASTEXITCODE -ne 0) { throw '누락된 input 파일을 준비하지 못했습니다.' }
    & wsl.exe -d Ubuntu --cd $selected --exec bash ./start.sh
} else {
    & wsl.exe -d Ubuntu --cd $selected --exec bash -c "set -euo pipefail; curl -fsSL --retry 3 $bootstrap | bash"
}
$lessonStatus = $LASTEXITCODE
if ($lessonStatus -ne 0) {
    Write-Host ('실습 시작 중 오류가 발생했습니다. 오류 코드: '+$lessonStatus)
    Read-Host '오류 내용을 확인한 뒤 Enter를 누르십시오' | Out-Null
}
exit $lessonStatus
