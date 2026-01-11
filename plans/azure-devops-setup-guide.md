# Azure DevOps Setup Guide

## Prerequisites
- Azure CLI installed and configured
- Appropriate permissions in Azure DevOps organization
- Git installed

## Step 1: Authenticate with Azure

```powershell
# Login to Azure
az login

# Set default subscription (if needed)
az account set --subscription "Your Subscription Name"
```

## Step 2: Install Azure DevOps Extension

```powershell
# Install Azure DevOps extension
az extension add --name azure-devops

# Verify installation
az devops --help
```

## Step 3: Configure Default Organization

```powershell
# Set default Azure DevOps organization
az devops configure --organization https://dev.azure.com/tengtium-io/

# Verify configuration
az devops project list
```

## Step 4: Create the Project

```powershell
# Create the project
az devops project create --name "CQRSCleanApi-Improvements" --description "Improvements for CQRS Clean Architecture API"

# Verify project creation
az devops project show --project "CQRSCleanApi-Improvements"
```

## Step 5: Configure Teams and Areas

```powershell
# Set project context
az devops configure --project "CQRSCleanApi-Improvements"

# Create teams
az devops team create --name "Architecture Team" --description "High-level design decisions and patterns"
az devops team create --name "Development Team" --description "Implementation of features and tasks"
az devops team create --name "DevOps Team" --description "CI/CD pipeline and infrastructure"
az devops team create --name "QA Team" --description "Testing and quality assurance"

# List teams to verify
az devops team list
```

## Step 6: Create Areas (Iterations)

```powershell
# Create areas (work item types)
az boards area project create --path "Architecture" --name "Architecture"
az boards area project create --path "Development" --name "Development"
az boards area project create --path "DevOps" --name "DevOps"
az boards area project create --path "QA" --name "QA"

# Create iterations (sprints)
az boards iteration project create --path "Sprint 0" --name "Sprint 0" --start-date "2024-01-01" --finish-date "2024-01-07"
az boards iteration project create --path "Sprint 1" --name "Sprint 1" --start-date "2024-01-08" --finish-date "2024-01-21"
az boards iteration project create --path "Sprint 2" --name "Sprint 2" --start-date "2024-01-22" --finish-date "2024-02-04"
az boards iteration project create --path "Sprint 3" --name "Sprint 3" --start-date "2024-02-05" --finish-date "2024-02-18"
az boards iteration project create --path "Sprint 4" --name "Sprint 4" --start-date "2024-02-19" --finish-date "2024-03-03"
az boards iteration project create --path "Sprint 5" --name "Sprint 5" --start-date "2024-03-04" --finish-date "2024-03-17"
```

## Step 7: Create Epics

```powershell
# Epic 1: Code Quality & Maintainability
az boards work-item create --title "Code Quality & Maintainability" --type "Epic" --description "Improve code organization, remove technical debt, and enhance maintainability" --area-path "Architecture" --iteration-path "Sprint 1"

# Epic 2: Security Implementation
az boards work-item create --title "Security Implementation" --type "Epic" --description "Implement comprehensive security measures to protect API and data" --area-path "Architecture" --iteration-path "Sprint 1"

# Epic 3: Monitoring & Observability
az boards work-item create --title "Monitoring & Observability" --type "Epic" --description "Implement comprehensive logging, monitoring, and health checks" --area-path "Architecture" --iteration-path "Sprint 2"

# Epic 4: Performance Optimization
az boards work-item create --title "Performance Optimization" --type "Epic" --description "Optimize API performance through caching, query optimization, and resource management" --area-path "Architecture" --iteration-path "Sprint 3"

# Epic 5: API Design & Usability
az boards work-item create --title "API Design & Usability" --type "Epic" --description "Enhance API design with versioning, HATEOAS, and improved error responses" --area-path "Architecture" --iteration-path "Sprint 4"

# Epic 6: Testing & Quality Assurance
az boards work-item create --title "Testing & Quality Assurance" --type "Epic" --description "Implement comprehensive testing strategy including unit, integration, and end-to-end tests" --area-path "Architecture" --iteration-path "Sprint 5"

# Epic 7: CI/CD & DevOps
az boards work-item create --title "CI/CD & DevOps" --type "Epic" --description "Implement robust CI/CD pipeline with automated testing and deployment" --area-path "DevOps" --iteration-path "Sprint 0"

# Epic 8: Documentation & Knowledge Sharing
az boards work-item create --title "Documentation & Knowledge Sharing" --type "Epic" --description "Create comprehensive documentation and knowledge sharing mechanisms" --area-path "Architecture" --iteration-path "Sprint 5"

# Epic 9: Advanced Features
az boards work-item create --title "Advanced Features" --type "Epic" --description "Implement advanced features like event sourcing, background jobs, and feature flags" --area-path "Architecture" --iteration-path "Sprint 5"
```

## Step 8: Create Features (Sample for First Epic)

```powershell
# Get Epic IDs first (you'll need to note these from the output)
az boards work-item query --query "SELECT [System.Id], [System.Title] FROM WorkItems WHERE [System.WorkItemType] = 'Epic' AND [System.TeamProject] = 'CQRSCleanApi-Improvements'"

# Create Features under Epic 1 (replace EPIC_ID with actual ID)
az boards work-item create --title "Code Cleanup" --type "Feature" --description "Remove technical debt and improve code organization" --area-path "Development" --iteration-path "Sprint 1" --parent EPIC_ID
az boards work-item create --title "Refactoring Large Components" --type "Feature" --description "Break down large classes and methods into smaller, focused components" --area-path "Development" --iteration-path "Sprint 1" --parent EPIC_ID
az boards work-item create --title "Code Standards Implementation" --type "Feature" --description "Implement and enforce coding standards across project" --area-path "Development" --iteration-path "Sprint 1" --parent EPIC_ID
```

## Step 9: Create User Stories (Sample for First Feature)

```powershell
# Get Feature IDs (note these from output)
az boards work-item query --query "SELECT [System.Id], [System.Title] FROM WorkItems WHERE [System.WorkItemType] = 'Feature' AND [System.TeamProject] = 'CQRSCleanApi-Improvements'"

# Create User Stories under Feature 1 (replace FEATURE_ID with actual ID)
az boards work-item create --title "Remove Commented Code" --type "User Story" --description "As a Developer, I want to remove all commented code blocks from codebase, so that code is cleaner and easier to maintain" --area-path "Development" --iteration-path "Sprint 1" --parent FEATURE_ID --assigned-to "Developer Name"

az boards work-item create --title "Standardize Code Formatting" --type "User Story" --description "As a Developer, I want to standardize code formatting across project, so that codebase is consistent and readable" --area-path "Development" --iteration-path "Sprint 1" --parent FEATURE_ID --assigned-to "Developer Name"
```

## Step 10: Create Tasks (Sample for First User Story)

```powershell
# Get User Story IDs
az boards work-item query --query "SELECT [System.Id], [System.Title] FROM WorkItems WHERE [System.WorkItemType] = 'User Story' AND [System.TeamProject] = 'CQRSCleanApi-Improvements'"

# Create Tasks under User Story (replace STORY_ID with actual ID)
az boards work-item create --title "Scan Codebase for Commented Code" --type "Task" --description "Search for and document all commented code blocks" --area-path "Development" --iteration-path "Sprint 1" --parent STORY_ID --assigned-to "Developer Name" --effort 4

az boards work-item create --title "Remove Commented Code Blocks" --type "Task" --description "Remove all commented code while preserving documentation" --area-path "Development" --iteration-path "Sprint 1" --parent STORY_ID --assigned-to "Developer Name" --effort 8

az boards work-item create --title "Update TODO Comments to Work Items" --type "Task" --description "Convert TODO comments to actual work items" --area-path "Development" --iteration-path "Sprint 1" --parent STORY_ID --assigned-to "Developer Name" --effort 4
```

## Step 11: Configure Board Columns

```powershell
# Create board columns (this might need to be done through UI)
# The Azure CLI has limited board configuration capabilities
# Most board configuration is done through the web interface

# Navigate to: https://dev.azure.com/tengtium-io/CQRSCleanApi-Improvements/_boards/boards/Board
# Configure columns: Backlog, To Do, In Progress, Code Review, Testing, Done
```

## Step 12: Set Up Git Repository

```powershell
# Clone existing repository
git clone https://github.com/your-repo/CQRSCleanApi.git
cd CQRSCleanApi

# Add Azure DevOps as remote
git remote add azure https://tengtium-io@dev.azure.com/tengtium-io/CQRSCleanApi-Improvements/_git/CQRSCleanApi-Improvements

# Push to Azure DevOps
git push azure main
```

## Step 13: Create Service Connection for CI/CD

```powershell
# Create service connection (this needs to be done through UI)
# Navigate to: https://dev.azure.com/tengtium-io/CQRSCleanApi-Improvements/_settings/adminservices

# Create service connections for:
# - Azure subscription
# - GitHub (if needed)
# - External services
```

## Step 14: Create Initial Pipeline

```powershell
# Create pipeline from YAML file
az pipelines create --name "CQRS-API-CI" --description "Build and release pipeline for CQRS API" --repository CQRSCleanApi-Improvements --branch main --yaml-path azure-pipelines.yml

# Or create through web interface at:
# https://dev.azure.com/tengtium-io/CQRSCleanApi-Improvements/_build/definition
```

## Verification Steps

### 1. Verify Project Creation
```powershell
az devops project show --project "CQRSCleanApi-Improvements"
```

### 2. Verify Teams
```powershell
az devops team list --project "CQRSCleanApi-Improvements"
```

### 3. Verify Work Items
```powershell
az boards work-item query --query "SELECT [System.Id], [System.Title], [System.WorkItemType] FROM WorkItems WHERE [System.TeamProject] = 'CQRSCleanApi-Improvements'"
```

### 4. Verify Repository
```powershell
az repos list --project "CQRSCleanApi-Improvements"
```

## Next Steps After Setup

1. **Configure Board Layout** through web interface
2. **Create All Remaining Work Items** using the patterns above
3. **Set Up Pipelines** using the detailed CI/CD configuration
4. **Configure Notifications** and alerts
5. **Invite Team Members** and assign permissions

## Automation Script

You can create a PowerShell script to automate most of these steps:

```powershell
# setup-azure-devops.ps1
param(
    [string]$organization = "https://dev.azure.com/tengtium-io/",
    [string]$projectName = "CQRSCleanApi-Improvements"
)

# Login and configure
az login
az devops configure --organization $organization
az devops configure --project $projectName

# Create project
Write-Host "Creating project..."
az devops project create --name $projectName --description "Improvements for CQRS Clean Architecture API"

# Create teams
Write-Host "Creating teams..."
az devops team create --name "Architecture Team" --description "High-level design decisions and patterns"
az devops team create --name "Development Team" --description "Implementation of features and tasks"
az devops team create --name "DevOps Team" --description "CI/CD pipeline and infrastructure"
az devops team create --name "QA Team" --description "Testing and quality assurance"

# Create epics
Write-Host "Creating epics..."
# ... (epic creation commands from above)

Write-Host "Setup complete!"
```

## Common Issues and Solutions

### Issue: Permission Denied
**Solution**: Ensure you have Project Collection Administrator or Project Administrator permissions

### Issue: Extension Not Found
**Solution**: Run `az extension update --name azure-devops`

### Issue: Work Item Type Not Found
**Solution**: Ensure the project template supports the work item types (Agile, Scrum, or CMMI)

### Issue: Git Repository Not Found
**Solution**: Initialize the repository first or import from existing source

## Resources

- [Azure DevOps CLI Documentation](https://docs.microsoft.com/en-us/azure/devops/cli/)
- [Azure DevOps Boards Documentation](https://docs.microsoft.com/en-us/azure/devops/boards/)
- [Azure Pipelines Documentation](https://docs.microsoft.com/en-us/azure/devops/pipelines/)