# Azure DevOps Setup Script

Copy the following PowerShell script and save it as `setup-azure-devops.ps1`, then execute it in PowerShell to automatically set up your Azure DevOps project.

```powershell
# Azure DevOps Setup Script for CQRS API Improvements
# Run this script in PowerShell to set up the complete project structure

param(
    [string]$organization = "https://dev.azure.com/tengtium-io/",
    [string]$projectName = "CQRSCleanApi-Improvements",
    [string]$description = "Improvements for CQRS Clean Architecture API"
)

Write-Host "Setting up Azure DevOps project: $projectName" -ForegroundColor Green
Write-Host "Organization: $organization" -ForegroundColor Green

# Step 1: Login to Azure
Write-Host "`nStep 1: Authenticating with Azure..." -ForegroundColor Yellow
try {
    az login
    Write-Host "Successfully authenticated with Azure" -ForegroundColor Green
}
catch {
    Write-Host "Failed to authenticate with Azure. Please run 'az login' manually." -ForegroundColor Red
    exit 1
}

# Step 2: Install Azure DevOps Extension
Write-Host "`nStep 2: Installing Azure DevOps extension..." -ForegroundColor Yellow
try {
    az extension add --name azure-devops
    az extension update --name azure-devops
    Write-Host "Azure DevOps extension installed/updated" -ForegroundColor Green
}
catch {
    Write-Host "Failed to install Azure DevOps extension" -ForegroundColor Red
    exit 1
}

# Step 3: Configure Default Organization
Write-Host "`nStep 3: Configuring default organization..." -ForegroundColor Yellow
az devops configure --organization $organization
Write-Host "Default organization configured" -ForegroundColor Green

# Step 4: Create the Project
Write-Host "`nStep 4: Creating project '$projectName'..." -ForegroundColor Yellow
try {
    az devops project create --name $projectName --description $description
    Write-Host "Project '$projectName' created successfully" -ForegroundColor Green
}
catch {
    Write-Host "Project may already exist or creation failed. Continuing with setup..." -ForegroundColor Yellow
}

# Step 5: Set Project Context
az devops configure --project $projectName

# Step 6: Create Teams
Write-Host "`nStep 5: Creating teams..." -ForegroundColor Yellow

$teams = @(
    @{Name="Architecture Team"; Description="High-level design decisions and patterns"},
    @{Name="Development Team"; Description="Implementation of features and tasks"},
    @{Name="DevOps Team"; Description="CI/CD pipeline and infrastructure"},
    @{Name="QA Team"; Description="Testing and quality assurance"}
)

foreach ($team in $teams) {
    try {
        az devops team create --name $team.Name --description $team.Description
        Write-Host "Created team: $($team.Name)" -ForegroundColor Green
    }
    catch {
        Write-Host "Team '$($team.Name)' may already exist" -ForegroundColor Yellow
    }
}

# Step 7: Create Sprints (Iterations)
Write-Host "`nStep 6: Creating sprints..." -ForegroundColor Yellow

$sprints = @(
    @{Name="Sprint 0"; StartDate="2024-01-01"; EndDate="2024-01-07"},
    @{Name="Sprint 1"; StartDate="2024-01-08"; EndDate="2024-01-21"},
    @{Name="Sprint 2"; StartDate="2024-01-22"; EndDate="2024-02-04"},
    @{Name="Sprint 3"; StartDate="2024-02-05"; EndDate="2024-02-18"},
    @{Name="Sprint 4"; StartDate="2024-02-19"; EndDate="2024-03-03"},
    @{Name="Sprint 5"; StartDate="2024-03-04"; EndDate="2024-03-17"}
)

foreach ($sprint in $sprints) {
    try {
        az boards iteration project create --path $sprint.Name --name $sprint.Name --start-date $sprint.StartDate --finish-date $sprint.EndDate
        Write-Host "Created sprint: $($sprint.Name)" -ForegroundColor Green
    }
    catch {
        Write-Host "Sprint '$($sprint.Name)' may already exist" -ForegroundColor Yellow
    }
}

# Step 8: Create Epics
Write-Host "`nStep 7: Creating epics..." -ForegroundColor Yellow

$epics = @(
    @{Title="Code Quality & Maintainability"; Description="Improve code organization, remove technical debt, and enhance maintainability"; Iteration="Sprint 1"},
    @{Title="Security Implementation"; Description="Implement comprehensive security measures to protect API and data"; Iteration="Sprint 1"},
    @{Title="Monitoring & Observability"; Description="Implement comprehensive logging, monitoring, and health checks"; Iteration="Sprint 2"},
    @{Title="Performance Optimization"; Description="Optimize API performance through caching, query optimization, and resource management"; Iteration="Sprint 3"},
    @{Title="API Design & Usability"; Description="Enhance API design with versioning, HATEOAS, and improved error responses"; Iteration="Sprint 4"},
    @{Title="Testing & Quality Assurance"; Description="Implement comprehensive testing strategy including unit, integration, and end-to-end tests"; Iteration="Sprint 5"},
    @{Title="CI/CD & DevOps"; Description="Implement robust CI/CD pipeline with automated testing and deployment"; Iteration="Sprint 0"},
    @{Title="Documentation & Knowledge Sharing"; Description="Create comprehensive documentation and knowledge sharing mechanisms"; Iteration="Sprint 5"},
    @{Title="Advanced Features"; Description="Implement advanced features like event sourcing, background jobs, and feature flags"; Iteration="Sprint 5"}
)

$epicIds = @()
foreach ($epic in $epics) {
    try {
        $result = az boards work-item create --title $epic.Title --type "Epic" --description $epic.Description --area-path "Architecture" --iteration-path $epic.Iteration --query "{id}"
        $epicId = ($result | ConvertFrom-Json).id
        $epicIds += @{Title=$epic.Title; Id=$epicId}
        Write-Host "Created epic: $($epic.Title) (ID: $epicId)" -ForegroundColor Green
    }
    catch {
        Write-Host "Failed to create epic: $($epic.Title)" -ForegroundColor Red
    }
}

# Step 9: Create Features for First Epic (Code Quality)
Write-Host "`nStep 8: Creating features for Code Quality epic..." -ForegroundColor Yellow

$codeQualityEpic = $epicIds | Where-Object { $_.Title -eq "Code Quality & Maintainability" }
if ($codeQualityEpic) {
    $features = @(
        @{Title="Code Cleanup"; Description="Remove technical debt and improve code organization"},
        @{Title="Refactoring Large Components"; Description="Break down large classes and methods into smaller, focused components"},
        @{Title="Code Standards Implementation"; Description="Implement and enforce coding standards across project"}
    )
    
    foreach ($feature in $features) {
        try {
            az boards work-item create --title $feature.Title --type "Feature" --description $feature.Description --area-path "Development" --iteration-path "Sprint 1" --parent $codeQualityEpic.Id
            Write-Host "Created feature: $($feature.Title)" -ForegroundColor Green
        }
        catch {
            Write-Host "Failed to create feature: $($feature.Title)" -ForegroundColor Red
        }
    }
}

# Step 10: Create User Stories for First Feature
Write-Host "`nStep 9: Creating user stories..." -ForegroundColor Yellow

try {
    # Get feature ID for "Code Cleanup"
    $featureResult = az boards work-item query --query "SELECT [System.Id] FROM WorkItems WHERE [System.WorkItemType] = 'Feature' AND [System.Title] = 'Code Cleanup' AND [System.TeamProject] = '$projectName'"
    $featureId = ($featureResult | ConvertFrom-Json)[0].id
    
    if ($featureId) {
        $userStories = @(
            @{Title="Remove Commented Code"; Description="As a Developer, I want to remove all commented code blocks from codebase, so that code is cleaner and easier to maintain"; Effort=5},
            @{Title="Standardize Code Formatting"; Description="As a Developer, I want to standardize code formatting across project, so that codebase is consistent and readable"; Effort=3}
        )
        
        foreach ($story in $userStories) {
            try {
                az boards work-item create --title $story.Title --type "User Story" --description $story.Description --area-path "Development" --iteration-path "Sprint 1" --parent $featureId --assigned-to "Developer" --effort $story.Effort
                Write-Host "Created user story: $($story.Title)" -ForegroundColor Green
            }
            catch {
                Write-Host "Failed to create user story: $($story.Title)" -ForegroundColor Red
            }
        }
    }
}
catch {
    Write-Host "Failed to query features or create user stories" -ForegroundColor Red
}

# Step 11: Display Summary
Write-Host "`nSetup Summary:" -ForegroundColor Cyan
Write-Host "=================" -ForegroundColor Cyan
Write-Host "✓ Project: $projectName" -ForegroundColor Green
Write-Host "✓ Organization: $organization" -ForegroundColor Green
Write-Host "✓ Teams: $($teams.Count) created" -ForegroundColor Green
Write-Host "✓ Sprints: $($sprints.Count) created" -ForegroundColor Green
Write-Host "✓ Epics: $($epics.Count) created" -ForegroundColor Green
Write-Host "=================" -ForegroundColor Cyan

Write-Host "`nNext Steps:" -ForegroundColor Yellow
Write-Host "1. Navigate to: $organization$projectName" -ForegroundColor White
Write-Host "2. Configure board columns (Backlog, To Do, In Progress, Code Review, Testing, Done)" -ForegroundColor White
Write-Host "3. Create remaining work items using patterns from the plan" -ForegroundColor White
Write-Host "4. Set up CI/CD pipeline using the cicd-pipeline.md guide" -ForegroundColor White
Write-Host "5. Invite team members and assign work" -ForegroundColor White

Write-Host "`nSetup complete!" -ForegroundColor Green
```

## How to Run This Script

1. Open PowerShell as Administrator
2. Navigate to your working directory
3. Copy and save the script above as `setup-azure-devops.ps1`
4. Run the script: `.\setup-azure-devops.ps1`
5. Follow the prompts to authenticate with Azure

## What the Script Does

1. **Authenticates** with Azure CLI
2. **Installs** Azure DevOps extension
3. **Creates** the project "CQRSCleanApi-Improvements"
4. **Sets up** 4 teams (Architecture, Development, DevOps, QA)
5. **Creates** 6 sprints (Sprint 0-5)
6. **Creates** 9 epics for all improvement areas
7. **Creates** initial features and user stories
8. **Provides** next steps for completion

## Manual Steps After Script

1. **Configure Board Layout** through web interface
2. **Create All Remaining Work Items** using patterns from the plan
3. **Set Up Pipelines** using the detailed CI/CD configuration
4. **Invite Team Members** and assign permissions
5. **Configure Notifications** and alerts

## Verification

After running the script, verify the setup by:

```powershell
# Check project
az devops project show --project "CQRSCleanApi-Improvements"

# Check teams
az devops team list --project "CQRSCleanApi-Improvements"

# Check work items
az boards work-item query --query "SELECT [System.Id], [System.Title], [System.WorkItemType] FROM WorkItems WHERE [System.TeamProject] = 'CQRSCleanApi-Improvements'"
```

This script will set up the complete project structure in Azure DevOps, giving you a solid foundation for implementing the CQRS API improvements.