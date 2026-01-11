# Quick Azure DevOps Agile Setup
# Run this script to create your project with proper Agile hierarchy

param(
    [string]$Organization = "https://dev.azure.com/tengtium-io",
    [string]$ProjectName = "CQRSCleanApi-Improvements"
)

Write-Host "================================" -ForegroundColor Magenta
Write-Host "Azure DevOps AGILE Project Setup" -ForegroundColor Magenta
Write-Host "================================" -ForegroundColor Magenta
Write-Host ""

# Check Azure CLI
Write-Host "Checking prerequisites..." -ForegroundColor Cyan
try {
    az version | Out-Null
    Write-Host "  Azure CLI: OK" -ForegroundColor Green
} catch {
    Write-Host "  ERROR: Azure CLI not installed" -ForegroundColor Red
    exit 1
}

# Configure defaults
Write-Host "Configuring Azure DevOps..." -ForegroundColor Cyan
az devops configure --defaults organization=$Organization project=$ProjectName

# Create project with Agile template
Write-Host ""
Write-Host "Creating project with Agile template..." -ForegroundColor Cyan
az devops project create `
    --name $ProjectName `
    --description "CQRS API Improvements with Agile process" `
    --process Agile `
    --source-control git `
    --visibility private

Write-Host "  Project created!" -ForegroundColor Green

# Create teams
Write-Host ""
Write-Host "Creating teams..." -ForegroundColor Cyan
az devops team create --name "Architecture Team" | Out-Null
az devops team create --name "Development Team" | Out-Null
az devops team create --name "DevOps Team" | Out-Null
az devops team create --name "QA Team" | Out-Null
Write-Host "  4 teams created!" -ForegroundColor Green

# Create sprints
Write-Host ""
Write-Host "Creating sprints..." -ForegroundColor Cyan
$today = Get-Date
$monday = $today.AddDays((8 - [int]$today.DayOfWeek) % 7)

$sprint0Start = $monday.ToString("yyyy-MM-dd")
$sprint0End = $monday.AddDays(6).ToString("yyyy-MM-dd")
az boards iteration project create --name "Sprint 0" --start-date $sprint0Start --finish-date $sprint0End | Out-Null

$sprint1Start = $monday.AddDays(7).ToString("yyyy-MM-dd")
$sprint1End = $monday.AddDays(20).ToString("yyyy-MM-dd")
az boards iteration project create --name "Sprint 1" --start-date $sprint1Start --finish-date $sprint1End | Out-Null

$sprint2Start = $monday.AddDays(21).ToString("yyyy-MM-dd")
$sprint2End = $monday.AddDays(34).ToString("yyyy-MM-dd")
az boards iteration project create --name "Sprint 2" --start-date $sprint2Start --finish-date $sprint2End | Out-Null

Write-Host "  Sprints created!" -ForegroundColor Green

# Create Epic
Write-Host ""
Write-Host "Creating Epic..." -ForegroundColor Cyan
$epic = az boards work-item create `
    --title "Security Implementation" `
    --type "Epic" `
    --description "Implement comprehensive security measures" `
    --output json | ConvertFrom-Json

Write-Host "  Epic created (ID: $($epic.id))" -ForegroundColor Green

# Create Feature under Epic
Write-Host ""
Write-Host "Creating Feature..." -ForegroundColor Cyan
$feature = az boards work-item create `
    --title "Authentication System" `
    --type "Feature" `
    --description "Implement JWT-based authentication" `
    --output json | ConvertFrom-Json

az boards work-item relation add `
    --id $feature.id `
    --relation-type "System.LinkTypes.Hierarchy-Reverse" `
    --target-id $epic.id | Out-Null

Write-Host "  Feature created (ID: $($feature.id))" -ForegroundColor Green

# Create User Story under Feature
Write-Host ""
Write-Host "Creating User Story..." -ForegroundColor Cyan
$story = az boards work-item create `
    --title "Implement JWT Authentication" `
    --type "User Story" `
    --description "As a System Admin, I want JWT authentication implemented" `
    --iteration "Sprint 1" `
    --output json | ConvertFrom-Json

az boards work-item relation add `
    --id $story.id `
    --relation-type "System.LinkTypes.Hierarchy-Reverse" `
    --target-id $feature.id | Out-Null

Write-Host "  User Story created (ID: $($story.id))" -ForegroundColor Green

# Create Tasks under User Story
Write-Host ""
Write-Host "Creating Tasks..." -ForegroundColor Cyan

$task1 = az boards work-item create `
    --title "Install JWT packages" `
    --type "Task" `
    --iteration "Sprint 1" `
    --output json | ConvertFrom-Json

az boards work-item relation add `
    --id $task1.id `
    --relation-type "System.LinkTypes.Hierarchy-Reverse" `
    --target-id $story.id | Out-Null

$task2 = az boards work-item create `
    --title "Configure JWT token generation" `
    --type "Task" `
    --iteration "Sprint 1" `
    --output json | ConvertFrom-Json

az boards work-item relation add `
    --id $task2.id `
    --relation-type "System.LinkTypes.Hierarchy-Reverse" `
    --target-id $story.id | Out-Null

Write-Host "  Tasks created!" -ForegroundColor Green

# Summary
Write-Host ""
Write-Host "================================" -ForegroundColor Magenta
Write-Host "Setup Complete!" -ForegroundColor Green
Write-Host "================================" -ForegroundColor Magenta
Write-Host ""
Write-Host "Project URL: $Organization/$ProjectName" -ForegroundColor Cyan
Write-Host "Boards: $Organization/$ProjectName/_boards" -ForegroundColor Cyan
Write-Host ""
Write-Host "Hierarchy created:" -ForegroundColor Yellow
Write-Host "  Epic: Security Implementation (ID: $($epic.id))" -ForegroundColor White
Write-Host "    Feature: Authentication System (ID: $($feature.id))" -ForegroundColor White
Write-Host "      User Story: Implement JWT Authentication (ID: $($story.id))" -ForegroundColor White
Write-Host "        Task: Install JWT packages (ID: $($task1.id))" -ForegroundColor White
Write-Host "        Task: Configure JWT token generation (ID: $($task2.id))" -ForegroundColor White
Write-Host ""
Write-Host "Next: Navigate to the boards and add more work items following this pattern!" -ForegroundColor Green
Write-Host ""
