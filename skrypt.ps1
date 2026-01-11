$LocalRepoPath = "./nuget-local/localdebug"
$Configuration = "Release"

# Znajdowanie pliku rozwiązania
$SolutionFile = Get-ChildItem *.sln | Select-Object -First 1 -ExpandProperty FullName
if (-not $SolutionFile) { Throw "Nie znaleziono pliku .sln!" }

$GitHash = git rev-parse --short HEAD
Write-Host "Rozpoczynanie dla: $(Split-Path $SolutionFile -Leaf) (Hash: $GitHash)" -ForegroundColor Cyan

# Funkcja sprawdzająca, czy projekt jest przeznaczony do paczkowania
function Get-IsPackable {
    param ([string]$CsprojPath)
    if (-not (Test-Path $CsprojPath)) { return $false }
    [xml]$xml = Get-Content $CsprojPath
    $node = $xml.SelectSingleNode("/Project/PropertyGroup/IsPackable")
    if (-not $node) { return $true } # Domyślnie true w SDK-style projects
    return ($node.InnerText -eq "true")
}

# Funkcja pobierająca listę frameworków z projektu
function Get-TargetFrameworks {
    param ([string]$CsprojPath)
    [xml]$xml = Get-Content $CsprojPath
    # Sprawdź TargetFrameworks (liczba mnoga) lub TargetFramework (pojedynczy)
    $tfms = $xml.Project.PropertyGroup.TargetFrameworks
    if (-not $tfms) { $tfms = $xml.Project.PropertyGroup.TargetFramework }
    
    if ($tfms) {
        return $tfms -split ';' | Where-Object { $_ -ne "" }
    }
    return @()
}

Write-Host "--- Czyszczenie ---" -ForegroundColor Yellow
dotnet clean $SolutionFile --configuration $Configuration

Write-Host "--- Przywracanie pakietów ---" -ForegroundColor Yellow
dotnet restore $SolutionFile

Write-Host "--- Uruchamianie testów ---" -ForegroundColor Yellow
dotnet test $SolutionFile --no-restore --configuration $Configuration

Write-Host "--- Budowanie rozwiązania ---" -ForegroundColor Yellow
dotnet build $SolutionFile --configuration $Configuration --no-restore /p:InformationalVersion="$GitHash"

# Pobranie wszystkich projektów
$Projects = Get-ChildItem -Recurse *.csproj

foreach ($project in $Projects) {
    if (Get-IsPackable -CsprojPath $project.FullName) {
        Write-Host "`nPrzetwarzanie: $($project.Name)" -ForegroundColor Green

        # Pakowanie NuGet
        dotnet pack $project.FullName --configuration $Configuration --no-build --output $LocalRepoPath

        # Publikacja dla każdego wykrytego frameworka
        $DetectedTfms = Get-TargetFrameworks -CsprojPath $project.FullName
        
        foreach ($tfm in $DetectedTfms) {
            Write-Host "  Publikowanie dla: $tfm" -ForegroundColor Cyan
            
            # Użycie pełnych nazw parametrów, aby uniknąć błędów interpretacji
            dotnet publish $project.FullName `
                --configuration $Configuration `
                --framework $tfm `
                --no-build `
                --output "./publish/$($project.BaseName)/$tfm"
        }
    }
}

# Opcjonalne: Pchanie paczek do lokalnego folderu (odkomentuj jeśli potrzebujesz)
# Write-Host "`n--- Pchanie pakietów do lokalnego repozytorium ---" -ForegroundColor Yellow
# if (-not (Test-Path $LocalRepoPath)) { New-Item -ItemType Directory -Path $LocalRepoPath }
# Get-ChildItem "$LocalRepoPath/*.nupkg" | ForEach-Object {
#     dotnet nuget push $_.FullName --source $LocalRepoPath --skip-duplicate
# }

Write-Host "`nProces zakończony pomyślnie!" -ForegroundColor Green