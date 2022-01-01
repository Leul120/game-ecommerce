# Efficient back-dated commit generator
$sourceDir = "..\medusa-develop"
$targetDir = "."
$startDate = Get-Date "2022-01-01"
$endDate = Get-Date "2023-04-30"

# Get all files
$allFiles = Get-ChildItem -Path $sourceDir -Recurse -File | Sort-Object FullName
$fileIndex = 0
$totalFiles = $allFiles.Count

Write-Host "Processing $totalFiles files..."

# Commit message templates
$commitTypes = @(
    "Add", "Update", "Fix", "Improve", "Refactor", "Optimize", 
    "Implement", "Configure", "Enhance", "Modify", "Create", "Remove"
)

$components = @(
    "configuration", "documentation", "dependencies", "build system",
    "testing", "API", "UI components", "utilities", "middleware",
    "database", "authentication", "styling", "deployment", "CI/CD"
)

function Get-RandomCommitMessage {
    param([string]$fileName)
    $type = $commitTypes | Get-Random
    $component = $components | Get-Random
    return "$type $component - $fileName"
}

function Get-RandomTime {
    param([DateTime]$date)
    $hour = Get-Random -Minimum 8 -Maximum 19
    $minute = Get-Random -Minimum 0 -Maximum 59
    $second = Get-Random -Minimum 0 -Maximum 59
    return $date.Date.AddHours($hour).AddMinutes($minute).AddSeconds($second)
}

# Generate commits day by day
$commitDate = $startDate
$commitCount = 0

while ($commitDate -le $endDate -and $fileIndex -lt $totalFiles) {
    $commitsToday = Get-Random -Minimum 2 -Maximum 5
    
    for ($i = 0; $i -lt $commitsToday -and $fileIndex -lt $totalFiles; $i++) {
        # Copy 1-3 files for this commit
        $filesToCopy = Get-Random -Minimum 1 -Maximum 4
        $copiedNames = @()
        
        for ($j = 0; $j -lt $filesToCopy -and $fileIndex -lt $totalFiles; $j++) {
            $sourceFile = $allFiles[$fileIndex]
            $relativePath = $sourceFile.FullName.Replace((Resolve-Path $sourceDir), "")
            $targetPath = Join-Path $targetDir $relativePath.TrimStart('\')
            
            # Create directory
            $dir = Split-Path $targetPath -Parent
            if (-not (Test-Path $dir)) {
                New-Item -ItemType Directory -Path $dir -Force | Out-Null
            }
            
            Copy-Item -Path $sourceFile.FullName -Destination $targetPath -Force
            $copiedNames += $sourceFile.Name
            $fileIndex++
        }
        
        # Stage and commit
        git add .
        $randomTime = Get-RandomTime -date $commitDate
        $formattedDate = $randomTime.ToString("yyyy-MM-dd HH:mm:ss")
        $fileDesc = if ($copiedNames.Count -eq 1) { $copiedNames[0] } 
                   else { "$($copiedNames.Count) files" }
        $message = Get-RandomCommitMessage -fileName $fileDesc
        
        git commit -m "$message" --date="$formattedDate"
        $commitCount++
        
        if ($commitCount % 50 -eq 0) {
            Write-Host "Progress: $commitCount commits, $fileIndex/$totalFiles files"
        }
    }
    
    $commitDate = $commitDate.AddDays(1)
}

Write-Host "Completed: $commitCount commits across all files"
