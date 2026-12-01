$null = (dotnet --list-sdks | Select-Object -Last 1) -match "^(\d+\.\d+)"
$targetFramework = "net$($matches[1])"

if ($targetFramework -notmatch "^net\d+\.\d+$") {
    Write-Host "Could not determine target framework"
    return
}

Write-Host "Setting target framework to $targetFramework"

$projectList = Get-ChildItem -Filter *.csproj -Recurse

Push-Location $PSScriptRoot

$processed = 0

$projectList | ForEach-Object {
    Push-Location $_.Directory
    $processed++

    Write-Progress -Id 0 `
        -Activity "Upgrading $($_.Name)" `
        -PercentComplete ($processed * 100 / $projectList.Length) `
        -Status "$($processed * 100 / $projectList.Length) %"

    if ( $_.Name -ne "AoC.Common.csproj" ) {
        dotnet add reference ..\..\AoC.Common\AoC.Common.csproj | Out-Null
    }
    $project = $_.FullName
    #Write-Host "Checking $project"
    [xml] $p = Get-Content $project
    $fw = $p.Project.PropertyGroup.TargetFramework
    if ($fw -eq $targetFramework) {
        #Write-Host "Project up-to-date"
        Pop-Location
        return
    }
    #Write-Host "`tUpgrading project to $targetFramework"
    $p.Project.PropertyGroup.TargetFramework = $targetFramework
    if (-not $p.Project.PropertyGroup.ImplicitUsings) {
        #Write-Host "`tEnabling implicit usings"
        $usings = $p.CreateElement("ImplicitUsings")
        $null = $usings.InnerText = "enable"
        $null = $p.Project.PropertyGroup.AppendChild($usings)
    }
    $p.Save($project)
    Pop-Location
}
Pop-Location