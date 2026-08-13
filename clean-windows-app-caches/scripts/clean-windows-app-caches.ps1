[CmdletBinding()]
param(
    [switch]$Execute,
    [switch]$IncludeBrowserCaches
)

$ErrorActionPreference = 'SilentlyContinue'
$userProfilePath = [Environment]::GetFolderPath('UserProfile')
$musicPath = [Environment]::GetFolderPath('MyMusic')

function Get-TreeBytes([string]$Path, [string]$Filter = '*') {
    if (-not (Test-Path -LiteralPath $Path)) { return [int64]0 }
    return [int64](Get-ChildItem -LiteralPath $Path -Force -File -Recurse -Filter $Filter -ErrorAction SilentlyContinue |
        Measure-Object -Property Length -Sum).Sum
}

function Test-SafeTarget([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { return $true }
    $item = Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
    return $item -and (($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -eq 0)
}

$targets = @(
    [pscustomobject]@{ Name='NVIDIA update residue'; Kind='Directory'; Path='C:\ProgramData\NVIDIA Corporation\NVIDIA app\UpdateFramework\ota-artifacts'; Filter='*' },
    [pscustomobject]@{ Name='Apple Music album artwork'; Kind='Files'; Path=(Join-Path $musicPath 'Apple Music'); Filter='*.jpeg' },
    [pscustomobject]@{ Name='Windows health diagnostic cache'; Kind='Directory'; Path='C:\Windows\Temp\Whesvc'; Filter='*' },
    [pscustomobject]@{ Name='Windows health diagnostic output'; Kind='Directory'; Path='C:\Windows\Temp\DiagOutputDir\Whesvc'; Filter='*' },
    [pscustomobject]@{ Name='PikPak player cache'; Kind='Directory'; Path=(Join-Path $userProfilePath 'AppData\Roaming\PikPak\Profiles\player-cache'); Filter='*' }
)

$cacheNames = @('Cache','Code Cache','GPUCache','DawnCache','DawnGraphiteCache','DawnWebGPUCache','GrShaderCache')
if ($IncludeBrowserCaches) {
    $edgeBase = Join-Path $userProfilePath 'AppData\Local\Microsoft\Edge\User Data'
    if (Test-Path -LiteralPath $edgeBase) {
        foreach ($profile in Get-ChildItem -LiteralPath $edgeBase -Force -Directory -ErrorAction SilentlyContinue) {
            foreach ($cacheName in $cacheNames) {
                $targets += [pscustomobject]@{ Name="Edge cache ($($profile.Name)/$cacheName)"; Kind='Directory'; Path=(Join-Path $profile.FullName $cacheName); Filter='*' }
            }
        }
    }
    $olkBase = Join-Path $userProfilePath 'AppData\Local\Microsoft\Olk\EBWebView'
    if (Test-Path -LiteralPath $olkBase) {
        foreach ($cache in Get-ChildItem -LiteralPath $olkBase -Force -Directory -Recurse -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -in $cacheNames }) {
            $targets += [pscustomobject]@{ Name="Outlook WebView cache ($($cache.Name))"; Kind='Directory'; Path=$cache.FullName; Filter='*' }
        }
    }
}

if ($Execute) {
    Get-Process -Name AppleMusic,PikPak -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
}

$results = foreach ($target in $targets) {
    $fullPath = [IO.Path]::GetFullPath($target.Path)
    $safe = Test-SafeTarget $fullPath
    $before = Get-TreeBytes $fullPath $target.Filter
    if ($Execute -and $safe -and $before -gt 0) {
        if ($target.Kind -eq 'Directory') {
            Remove-Item -LiteralPath $fullPath -Force -Recurse -ErrorAction SilentlyContinue
        } else {
            $rootPrefix = $fullPath.TrimEnd('\') + '\'
            foreach ($file in Get-ChildItem -LiteralPath $fullPath -Force -File -Recurse -Filter $target.Filter -ErrorAction SilentlyContinue) {
                if ($file.FullName.StartsWith($rootPrefix, [StringComparison]::OrdinalIgnoreCase) -and
                    (($file.Attributes -band [IO.FileAttributes]::ReparsePoint) -eq 0)) {
                    Remove-Item -LiteralPath $file.FullName -Force -ErrorAction SilentlyContinue
                }
            }
        }
    }
    $after = Get-TreeBytes $fullPath $target.Filter
    [pscustomobject]@{
        Action = if (-not $safe) { 'Skipped reparse point' } elseif ($Execute) { 'Clean' } else { 'Preview' }
        Name = $target.Name
        SizeGiB = [math]::Round($before / 1GB, 3)
        FreedGiB = [math]::Round(($before - $after) / 1GB, 3)
        RemainingGiB = [math]::Round($after / 1GB, 3)
        Path = $fullPath
    }
}

$results | Where-Object { $_.SizeGiB -gt 0 -or $_.RemainingGiB -gt 0 -or $_.Action -like 'Skipped*' } | Format-Table -AutoSize
$summary = [pscustomobject]@{
    Mode = if ($Execute) { 'Execute' } else { 'Preview' }
    CandidateGiB = [math]::Round((($results | Measure-Object -Property SizeGiB -Sum).Sum), 3)
    FreedGiB = [math]::Round((($results | Measure-Object -Property FreedGiB -Sum).Sum), 3)
    RemainingGiB = [math]::Round((($results | Measure-Object -Property RemainingGiB -Sum).Sum), 3)
}
$summary | Format-List
