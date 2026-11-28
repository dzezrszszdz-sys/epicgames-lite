$manifestDir = Join-Path $env:ProgramData "Epic\EpicGamesLauncher\Data\Manifests"

if (-not (Test-Path $manifestDir)) {
    Write-Host "Nem talalhato az Epic mappa: $manifestDir"
    Write-Host "Az Epic Games Launcher telepitve van es van letoltott jatek?"
    Read-Host "Enter a kilepeshez"
    exit
}

# Telepitett jatekok beolvasasa
$games = @()
foreach ($file in Get-ChildItem -Path $manifestDir -Filter *.item) {
    try {
        $m = Get-Content $file.FullName -Raw | ConvertFrom-Json
    } catch { continue }

    if (-not $m.DisplayName -or -not $m.LaunchExecutable) { continue }
    if (-not (Test-Path $m.InstallLocation)) { continue }

    $exe = Join-Path $m.InstallLocation $m.LaunchExecutable
    if (-not (Test-Path $exe)) { continue }

    # Ezek a jatekok csak az Epic launcheren keresztul indulnak (pl. Fortnite, Easy Anti-Cheat / BattlEye)
    $needsLauncher = ($m.DisplayName -like "Fortnite*") -or
                     ($m.AppName -eq "Fortnite") -or
                     (Test-Path (Join-Path $m.InstallLocation "EasyAntiCheat")) -or
                     (Test-Path (Join-Path $m.InstallLocation "BattlEye"))

    $games += [PSCustomObject]@{
        Name          = $m.DisplayName
        Exe           = $exe
        Dir           = $m.InstallLocation
        Args          = $m.LaunchCommand
        NeedsLauncher = $needsLauncher
        LauncherUrl   = "com.epicgames.launcher://apps/$($m.CatalogNamespace)%3A$($m.CatalogItemId)%3A$($m.AppName)?action=launch&silent=true"
    }
}

$games = @($games | Sort-Object Name)

if ($games.Count -eq 0) {
    Write-Host "Nincs telepitett jatek."
    Read-Host "Enter a kilepeshez"
    exit
}

function Start-Game($g) {
    if ($g.NeedsLauncher) {
        Write-Host "Inditas (Epic launcheren keresztul): $($g.Name) ..." -ForegroundColor Green
        Write-Host "A launcher a hatterben elindul, eltarthat par masodpercig." -ForegroundColor DarkGray
        Start-Process $g.LauncherUrl
        return
    }
    Write-Host "Inditas: $($g.Name) ..." -ForegroundColor Green
    if ($g.Args) {
        Start-Process -FilePath $g.Exe -WorkingDirectory $g.Dir -ArgumentList $g.Args
    } else {
        Start-Process -FilePath $g.Exe -WorkingDirectory $g.Dir
    }
}

$message = ""

while ($true) {
    Clear-Host
    Write-Host "=== Epic Lite ===" -ForegroundColor Cyan
    Write-Host ""
    foreach ($g in $games) {
        Write-Host ("  - " + $g.Name)
    }
    Write-Host ""
    if ($message) {
        Write-Host $message -ForegroundColor Yellow
        Write-Host ""
    }
    Write-Host "Ird be a jatek nevet (vagy a nev egy reszet). Kilepes: q"
    $input = (Read-Host "Jatek").Trim()

    if ($input -eq "" ) { $message = ""; continue }
    if ($input -eq "q" -or $input -eq "0") { break }

    # 1. pontos egyezes
    $exact = @($games | Where-Object { $_.Name -ieq $input })
    if ($exact.Count -eq 1) {
        Start-Game $exact[0]
        break
    }

    # 2. reszleges egyezes
    $matches = @($games | Where-Object { $_.Name -like "*$input*" })

    if ($matches.Count -eq 1) {
        Start-Game $matches[0]
        break
    } elseif ($matches.Count -gt 1) {
        $names = ($matches | ForEach-Object { $_.Name }) -join ", "
        $message = "Tobb talalat: $names`nIrj pontosabb nevet."
    } else {
        $message = "Nincs ilyen jatek: $input"
    }
}
