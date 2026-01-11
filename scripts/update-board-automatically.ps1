# Auto-update Azure DevOps Board Script
# This script monitors file changes and automatically updates Azure DevOps work items

param(
    [string]$ProjectPath = "c:/Users/Dante Salvador/source/repos/CQRSCleanApi",
    [string]$AzureDevOpsProject = "CQRSCleanApi-Improvements"
)

# Configuration for file patterns and their corresponding work items
$fileToWorkItem = @{
    # CI/CD Pipeline files
    "azure-pipelines/ci-cd.yml" = @{ Id = 822; State = "In Progress"; Activity = "Development" }
    ".github/workflows/ci-cd.yml" = @{ Id = 823; State = "In Progress"; Activity = "Development" }
    
    # Documentation files
    "README.md" = @{ Id = 1162; State = "In Progress"; Activity = "Documentation" }
    "docs/architecture.md" = @{ Id = 1165; State = "In Progress"; Activity = "Documentation" }
    
    # API project files
    "src/TestNest.Admin.API/Program.cs" = @{ Id = 825; State = "In Progress"; Activity = "Development" }
    "src/TestNest.Admin.API/ServiceRegistration.cs" = @{ Id = 826; State = "In Progress"; Activity = "Development" }
    
    # Test files
    "tests/TestNest.Admin.UnitTests/TestNest.Admin.UnitTests.csproj" = @{ Id = 1159; State = "In Progress"; Activity = "Testing" }
    "tests/TestNest.Admin.IntegrationTests/TestNest.Admin.IntegrationTests.csproj" = @{ Id = 1145; State = "In Progress"; Activity = "Testing" }
}

Write-Host "Starting automatic board updates..." -ForegroundColor Cyan
Write-Host "Monitoring file changes..." -ForegroundColor Cyan

# Create a file watcher to monitor changes
$watcher = New-Object System.IO.FileSystemWatcher -Path $ProjectPath -Filter "*" -IncludeSubdirectories -NotifyFilter FileName, DirectoryName, LastWrite, Creation

# Event handler for file changes
$onChange = {
    param($source, $e)
    
    $fullPath = $e.FullPath
    $relativePath = $fullPath.Replace($ProjectPath, "").TrimStart('\', '/')
    
    Write-Host "File changed: $relativePath" -ForegroundColor Yellow
    
    # Check if this file maps to a work item
    if ($fileToWorkItem.ContainsKey($relativePath)) {
        $workItem = $fileToWorkItem[$relativePath]
        
        # Update the work item
        try {
            az boards work-item update `
                --id $workItem.Id `
                --state $workItem.State `
                --fields "Microsoft.VSTS.Common.Activity=$($workItem.Activity)" | Out-Null
            
            Write-Host "Updated work item $($workItem.Id): $($relativePath)" -ForegroundColor Green
        } catch {
            Write-Host "Failed to update work item $($workItem.Id): $_" -ForegroundColor Red
        }
    }
}

# Register event handlers
$watcher.EnableRaisingEvents = $true
Register-ObjectEvent -InputObject $watcher -EventName Changed -Action $onChange -SourceIdentifier $watcher
Register-ObjectEvent -InputObject $watcher -EventName Created -Action $onChange -SourceIdentifier $watcher
Register-ObjectEvent -InputObject $watcher -EventName Deleted -Action $onChange -SourceIdentifier $watcher

Write-Host "File watcher is active. Press Ctrl+C to stop." -ForegroundColor Cyan
Write-Host ""

# Keep the script running
try {
    while ($true) {
        Start-Sleep -Seconds 5
    }
} finally {
    $watcher.Dispose()
    Write-Host "Stopped monitoring." -ForegroundColor Yellow
}