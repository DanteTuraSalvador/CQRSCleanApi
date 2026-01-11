# Master Implementation Script for CQRS API
# This script combines implementation, testing, and board management

param(
    [switch]$Initialize,
    [switch]$StartSprint,
    [switch]$UpdateWorkItem,
    [int]$WorkItemId,
    [string]$WorkItemState,
    [string]$WorkItemActivity
)

Write-Host "================================" -ForegroundColor Magenta
Write-Host "CQRS API Master Implementation Script" -ForegroundColor Magenta
Write-Host "================================" -ForegroundColor Magenta
Write-Host ""

# Configuration
$ProjectPath = "c:/Users/Dante Salvador/source/repos/CQRSCleanApi"
$GitHubRepo = "https://github.com/yourusername/CQRSCleanApi.git"
$AzureDevOpsProject = "CQRSCleanApi-Improvements"

# Initialize project
if ($Initialize) {
    Write-Host "Initializing project..." -ForegroundColor Yellow
    
    # 1. Create solution structure
    Write-Host "Creating solution structure..." -ForegroundColor Cyan
    if (!(Test-Path "$ProjectPath/src")) {
        New-Item -ItemType Directory -Path "$ProjectPath/src" -Force
    }
    if (!(Test-Path "$ProjectPath/tests")) {
        New-Item -ItemType Directory -Path "$ProjectPath/tests" -Force
    }
    if (!(Test-Path "$ProjectPath/docs")) {
        New-Item -ItemType Directory -Path "$ProjectPath/docs" -Force
    }
    if (!(Test-Path "$ProjectPath/scripts")) {
        New-Item -ItemType Directory -Path "$ProjectPath/scripts" -Force
    }
    if (!(Test-Path "$ProjectPath/azure-pipelines")) {
        New-Item -ItemType Directory -Path "$ProjectPath/azure-pipelines" -Force
    }
    
    # 2. Initialize git
    Write-Host "Initializing git repository..." -ForegroundColor Cyan
    Push-Location $ProjectPath
    git init | Out-Null
    git remote add origin $GitHubRepo | Out-Null
    
    # 3. Create initial commit
    Write-Host "Creating initial commit..." -ForegroundColor Cyan
    git add . | Out-Null
    git commit -m "feat: Initialize CQRS API project with clean architecture" | Out-Null
    
    # 4. Create develop branch
    Write-Host "Creating develop branch..." -ForegroundColor Cyan
    git checkout -b develop | Out-Null
    git push -u origin develop | Out-Null
    
    Write-Host "Project initialized!" -ForegroundColor Green
}

# Start Sprint
if ($StartSprint) {
    $sprintNumber = Read-Host -Prompt "Enter sprint number (0-5)"
    $sprintName = "Sprint $sprintNumber"
    
    Write-Host "Starting $sprintName..." -ForegroundColor Yellow
    
    # Get work items for this sprint
    $workItems = @()
    
    # Sprint 0 - Foundation
    if ($sprintNumber -eq 0) {
        $workItems += @(822, 823, 824, 825, 826, 827, 828, 829)
    }
    # Sprint 1 - Code Quality & Security
    elseif ($sprintNumber -eq 1) {
        $workItems += @(850, 877, 878, 879, 1045, 1072, 1073, 1074)
    }
    # Sprint 2 - Testing & Monitoring
    elseif ($sprintNumber -eq 2) {
        $workItems += @(1084, 1087, 1088, 1089, 1085, 1099, 1100, 1101)
    }
    # Sprint 3 - Performance & Caching
    elseif ($sprintNumber -eq 3) {
        $workItems += @(812, 815, 819, 813, 816, 817, 818)
    }
    # Sprint 4 - API Design & Documentation
    elseif ($sprintNumber -eq 4) {
        $workItems += @(889, 805, 806, 807, 808, 809, 810, 811)
    }
    # Sprint 5 - Advanced Features
    elseif ($sprintNumber -eq 5) {
        $workItems += @(1013, 1014, 1015, 1016, 1017, 1018, 1019, 1020)
    }
    
    # Update all work items to "To Do"
    foreach ($itemId in $workItems) {
        az boards work-item update `
            --id $itemId `
            --state "To Do" `
            --fields "Microsoft.VSTS.Common.Activity=Development" | Out-Null
        Write-Host "  Set work item $itemId to To Do" -ForegroundColor Gray
    }
    
    Write-Host "$sprintName started with $($workItems.Count) work items" -ForegroundColor Green
}

# Update Work Item
if ($UpdateWorkItem) {
    if (-not $WorkItemId) {
        $WorkItemId = Read-Host -Prompt "Enter work item ID"
    }
    if (-not $WorkItemState) {
        $WorkItemState = Read-Host -Prompt "Enter state (To Do, In Progress, Code Review, Testing, Done)"
    }
    if (-not $WorkItemActivity) {
        $WorkItemActivity = Read-Host -Prompt "Enter activity (Development, Documentation, Testing)"
    }
    
    $fields = @{}
    if ($WorkItemState) { $fields["System.State"] = $WorkItemState }
    if ($WorkItemActivity) { $fields["Microsoft.VSTS.Common.Activity"] = $WorkItemActivity }
    
    az boards work-item update `
        --id $WorkItemId `
        --fields ($fields.GetEnumerator() | ForEach-Object { "$($_.Key)=$($_.Value)" }) -join ' '
    
    Write-Host "Updated work item $WorkItemId" -ForegroundColor Green
}

# Run Tests
function Invoke-Tests {
    Write-Host "Running tests..." -ForegroundColor Yellow
    
    # Run unit tests
    Write-Host "Running unit tests..." -ForegroundColor Cyan
    Push-Location $ProjectPath
    dotnet test tests/TestNest.Admin.UnitTests/TestNest.Admin.UnitTests.csproj --configuration Release --no-build --logger trx --collect:"XPlat Code Coverage"
    
    # Run integration tests
    Write-Host "Running integration tests..." -ForegroundColor Cyan
    dotnet test tests/TestNest.Admin.IntegrationTests/TestNest.Admin.IntegrationTests.csproj --configuration Release --no-build --logger trx
    
    # Run API tests
    Write-Host "Running API tests..." -ForegroundColor Cyan
    # Add your API testing framework here
    
    Write-Host "All tests completed!" -ForegroundColor Green
}

# Generate Documentation
function Invoke-Documentation {
    Write-Host "Generating documentation..." -ForegroundColor Yellow
    
    # Generate API documentation
    Push-Location $ProjectPath/src/TestNest.Admin.API
    dotnet swagger --output ../docs/swagger.json
    
    # Create status report
    $statusReport = @"
# Implementation Status Report

## Date: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")

## Sprint Progress
- Current Sprint: $sprintName
- Work Items Completed: [Count]
- Work Items Remaining: [Count]

## Test Results
- Unit Tests: [Results]
- Integration Tests: [Results]
- API Tests: [Results]
- Code Coverage: [Percentage]%

## Issues Found
- [List of any issues]

## Next Steps
- [Next immediate actions]
"@
    
    $statusReport | Out-File -FilePath "$ProjectPath/docs/status-report.md" -Encoding UTF8
    
    Write-Host "Documentation generated!" -ForegroundColor Green
}

# Commit Changes
function Invoke-Commit {
    param([string]$Message)
    
    Write-Host "Committing changes..." -ForegroundColor Yellow
    
    Push-Location $ProjectPath
    git add .
    git commit -m $Message
    
    Write-Host "Changes committed!" -ForegroundColor Green
}

# Push to GitHub
function Invoke-Push {
    param([string]$Branch = "main")
    
    Write-Host "Pushing to GitHub ($Branch)..." -ForegroundColor Yellow
    
    Push-Location $ProjectPath
    git push origin $Branch
    
    Write-Host "Pushed to GitHub!" -ForegroundColor Green
}

# Main Menu
function Show-Menu {
    Write-Host ""
    Write-Host "CQRS API Implementation Menu" -ForegroundColor Magenta
    Write-Host "========================" -ForegroundColor Magenta
    Write-Host "1. Initialize project" -ForegroundColor White
    Write-Host "2. Start sprint" -ForegroundColor White
    Write-Host "3. Update work item" -ForegroundColor White
    Write-Host "4. Run tests" -ForegroundColor White
    Write-Host "5. Generate documentation" -ForegroundColor White
    Write-Host "6. Commit changes" -ForegroundColor White
    Write-Host "7. Push to GitHub" -ForegroundColor White
    Write-Host "8. Exit" -ForegroundColor White
    Write-Host ""
    $choice = Read-Host -Prompt "Select an option (1-8)"
    
    switch ($choice) {
        1 { Initialize }
        2 { StartSprint }
        3 { UpdateWorkItem }
        4 { Invoke-Tests }
        5 { Invoke-Documentation }
        6 { Invoke-Commit -Message (Read-Host -Prompt "Enter commit message") }
        7 { Invoke-Push -Branch (Read-Host -Prompt "Enter branch name") }
        8 { return }
    }
}

# Main execution
do {
    Show-Menu
} until ($choice -eq 8)

Write-Host "Goodbye!" -ForegroundColor Green