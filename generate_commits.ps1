# Back-dated commit history generator for madusa-develop project
# Date range: January 2022 to April 2023
# Commits: 2-4 per day with random times

# Set up variables
$sourceDir = "c:\Users\PC\Documents\clones\git back commit e-commerce\medusa-develop"
$targetDir = "c:\Users\PC\Documents\clones\git back commit e-commerce\madusa-develop-2"
$startDate = Get-Date "2022-01-01"
$endDate = Get-Date "2023-04-30"

# Get all files from source directory recursively
$allFiles = Get-ChildItem -Path $sourceDir -Recurse -File | Sort-Object FullName

# Initialize counters
$fileIndex = 0
$totalFiles = $allFiles.Count
$commitMessages = @(
    "Initial project setup",
    "Add configuration files",
    "Update dependencies",
    "Fix build issues",
    "Improve documentation",
    "Add new features",
    "Refactor code structure",
    "Update package.json",
    "Add tests",
    "Fix bugs",
    "Optimize performance",
    "Update README",
    "Add new components",
    "Improve error handling",
    "Update styling",
    "Add utility functions",
    "Fix linting issues",
    "Update API endpoints",
    "Add database schema",
    "Improve security",
    "Add CI/CD configuration",
    "Update environment variables",
    "Add new pages",
    "Fix responsive design",
    "Optimize images",
    "Add caching layer",
    "Update middleware",
    "Fix authentication",
    "Add logging system",
    "Improve user experience",
    "Update deployment scripts"
)

# Function to get random time for a date
function Get-RandomTime {
    param([DateTime]$date)
    $hour = Get-Random -Minimum 8 -Maximum 20  # Business hours 8AM-8PM
    $minute = Get-Random -Minimum 0 -Maximum 60
    $second = Get-Random -Minimum 0 -Maximum 60
    return $date.Date.AddHours($hour).AddMinutes($minute).AddSeconds($second)
}

# Function to get random commit message
function Get-RandomCommitMessage {
    param([int]$fileIndex, [string]$fileName)
    if ($fileIndex -eq 0) {
        return "Initial commit: Add $fileName"
    }
    if ($fileIndex -eq $totalFiles - 1) {
        return "Final commit: Add $fileName"
    }
    
    $baseMessage = $commitMessages | Get-Random
    $extension = [System.IO.Path]::GetExtension($fileName)
    
    switch ($extension) {
        ".js" { return "$baseMessage - JavaScript module" }
        ".ts" { return "$baseMessage - TypeScript module" }
        ".json" { return "$baseMessage - Configuration file" }
        ".md" { return "$baseMessage - Documentation" }
        ".yml" { return "$baseMessage - YAML configuration" }
        ".css" { return "$baseMessage - Styling" }
        ".html" { return "$baseMessage - HTML template" }
        default { return "$baseMessage - $fileName" }
    }
}

Write-Host "Starting back-dated commit generation..."
Write-Host "Total files to commit: $totalFiles"
Write-Host "Date range: $($startDate.ToString('yyyy-MM-dd')) to $($endDate.ToString('yyyy-MM-dd'))"

# Calculate total days in range
$totalDays = [Math]::Floor(($endDate - $startDate).TotalDays) + 1
Write-Host "Total days: $totalDays"

# Generate commits for each day
$commitDate = $startDate
$commitCount = 0

while ($commitDate -le $endDate) {
    # Determine number of commits for this day (2-4)
    $commitsToday = Get-Random -Minimum 2 -Maximum 5
    
    for ($i = 0; $i -lt $commitsToday -and $fileIndex -lt $totalFiles; $i++) {
        # Get random time for this commit
        $randomTime = Get-RandomTime -date $commitDate
        $formattedDate = $randomTime.ToString("yyyy-MM-dd HH:mm:ss")
        
        # Copy files for this commit (1-3 files per commit to make it realistic)
        $filesInCommit = Get-Random -Minimum 1 -Maximum 4
        $copiedFiles = @()
        
        for ($j = 0; $j -lt $filesInCommit -and $fileIndex -lt $totalFiles; $j++) {
            $sourceFile = $allFiles[$fileIndex]
            $relativePath = $sourceFile.FullName.Replace($sourceDir, "")
            $targetFile = Join-Path $targetDir $relativePath.TrimStart('\')
            
            # Create directory if it doesn't exist
            $targetDirName = Split-Path $targetFile -Parent
            if (-not (Test-Path $targetDirName)) {
                New-Item -ItemType Directory -Path $targetDirName -Force | Out-Null
            }
            
            # Copy file
            Copy-Item -Path $sourceFile.FullName -Destination $targetFile -Force
            $copiedFiles += Split-Path $sourceFile.Name -Leaf
            $fileIndex++
        }
        
        # Stage files
        Set-Location $targetDir
        git add .
        
        # Create commit message
        $fileName = if ($copiedFiles.Count -eq 1) { $copiedFiles[0] } 
                   elseif ($copiedFiles.Count -le 3) { $copiedFiles -join ", " } 
                   else { "$($copiedFiles.Count) files" }
        
        $commitMessage = Get-RandomCommitMessage -fileIndex $fileIndex -fileName $fileName
        
        # Commit with back-dated timestamp
        git commit -m "$commitMessage" --date="$formattedDate"
        
        $commitCount++
        Write-Host "Commit $commitCount`: $formattedDate - $commitMessage"
    }
    
    $commitDate = $commitDate.AddDays(1)
}

Write-Host "Completed! Generated $commitCount commits spanning $($totalDays) days"
Write-Host "Files processed: $fileIndex of $totalFiles"
