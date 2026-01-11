# Azure DevOps Setup Guide for CQRSCleanApi-Improvements

This guide will help you set up the complete Azure DevOps project structure for the CQRS API improvements.

## Quick Start

To set up the entire project in one command:

```powershell
.\Setup-AzureDevOps-Complete.ps1
```

This will create:
- ✅ The project in Azure DevOps
- ✅ 4 teams (Architecture, Development, DevOps, QA)
- ✅ 6 sprints (Sprint 0 through Sprint 5)
- ✅ 9 epics for all improvement areas
- ✅ 90 tasks (10 per epic) with proper linking and tags

## Prerequisites

1. **Azure CLI** - Install from: https://aka.ms/installazurecliwindows
2. **PowerShell 5.1+** - Usually pre-installed on Windows
3. **Azure Account** - With access to the tengtium-io organization

## Step-by-Step Instructions

### 1. Verify Prerequisites

Open PowerShell and check if Azure CLI is installed:

```powershell
az version
```

If not installed, download and install from the link above.

### 2. Navigate to the Plans Directory

```powershell
cd "c:\Users\Dante Salvador\source\repos\CQRSCleanApi\plans"
```

### 3. Run the Setup Script

**Option A: Complete Setup (Recommended for first time)**

```powershell
.\Setup-AzureDevOps-Complete.ps1
```

**Option B: Dry Run (See what would happen without making changes)**

```powershell
.\Setup-AzureDevOps-Complete.ps1 -WhatIf
```

**Option C: Partial Setup (Skip already created items)**

If you've already created the project and teams:

```powershell
.\Setup-AzureDevOps-Complete.ps1 -SkipProjectCreation -SkipTeamCreation
```

If you only want to create the remaining epics:

```powershell
.\Setup-AzureDevOps-Complete.ps1 -SkipProjectCreation -SkipTeamCreation -SkipSprintCreation
```

If you only want to create tasks for existing epics:

```powershell
.\Setup-AzureDevOps-Complete.ps1 -SkipProjectCreation -SkipTeamCreation -SkipSprintCreation -SkipEpicCreation
```

### 4. Authentication

When prompted:
1. A browser window will open
2. Sign in with your Azure credentials
3. Return to PowerShell - the script will continue automatically

### 5. Monitor Progress

The script will display colored output showing:
- ✓ Green checkmarks for successful operations
- ⚠ Yellow warnings for items that already exist (harmless)
- ✗ Red X's for errors (the script will stop on critical errors)

### 6. Review the Results

After completion, navigate to:
- **Boards**: https://dev.azure.com/tengtium-io/CQRSCleanApi-Improvements/_boards
- **Backlogs**: https://dev.azure.com/tengtium-io/CQRSCleanApi-Improvements/_backlogs

## Script Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| `-Organization` | Azure DevOps organization URL | `https://dev.azure.com/tengtium-io` |
| `-ProjectName` | Name of the project | `CQRSCleanApi-Improvements` |
| `-ProjectDescription` | Project description | `Systematic improvements for CQRS Clean Architecture API` |
| `-SkipProjectCreation` | Skip creating the project | `false` |
| `-SkipTeamCreation` | Skip creating teams | `false` |
| `-SkipSprintCreation` | Skip creating sprints | `false` |
| `-SkipEpicCreation` | Skip creating epics | `false` |
| `-SkipTaskCreation` | Skip creating tasks | `false` |
| `-WhatIf` | Show what would happen without making changes | `false` |

## What Gets Created

### Project Structure
- **Project**: CQRSCleanApi-Improvements
- **Process Template**: Agile
- **Version Control**: Git
- **Visibility**: Private

### Teams (4 total)
1. **Architecture Team** - High-level design decisions and patterns
2. **Development Team** - Implementation of features and tasks
3. **DevOps Team** - CI/CD pipeline and infrastructure
4. **QA Team** - Testing and quality assurance

### Sprints (6 total)
- **Sprint 0** (1 week) - Foundation & Setup
- **Sprint 1** (2 weeks) - Code Cleanup & Security
- **Sprint 2** (2 weeks) - Monitoring & Observability
- **Sprint 3** (2 weeks) - Performance & Caching
- **Sprint 4** (2 weeks) - API Design & Usability
- **Sprint 5** (2 weeks) - Testing & Documentation

Sprints start from the next Monday after you run the script.

### Epics (9 total)
1. Code Quality & Maintainability
2. Security Implementation
3. Monitoring & Observability
4. Performance Optimization
5. API Design & Usability
6. Testing & Quality Assurance
7. CI/CD & DevOps
8. Documentation & Knowledge Sharing
9. Advanced Features

### Tasks (90 total)
Each epic has 10 tasks categorized as:
- **[FEATURE]** - Major features (3 per epic)
- **[STORY]** - User stories (4 per epic)
- **[TECH]** - Technical tasks (2 per epic)
- **[DOC]** - Documentation tasks (1 per epic)

All tasks are:
- Linked to their parent epic
- Tagged with appropriate categories
- Assigned to the correct sprint/iteration
- Tagged by team (architecture, development, devops, qa, doc)

## Troubleshooting

### Error: "Azure CLI is not installed"
**Solution**: Install Azure CLI from https://aka.ms/installazurecliwindows

### Error: "az: command not found"
**Solution**: Restart PowerShell after installing Azure CLI

### Error: "Project already exists"
**Solution**: This is normal. The script will skip project creation and continue with other items. Or use `-SkipProjectCreation` flag.

### Error: "Team already exists"
**Solution**: This is normal and will be logged as a warning. The script continues.

### Error: "TF401232: Work item type 'Epic' is invalid"
**Solution**: Your project might be using a different process template. Check your project settings.

### Error: "Rate limiting"
**Solution**: The script includes automatic delays. If you still hit rate limits, you can run the script in stages using the skip flags.

## Alternative: Create Tasks Only

If you already have the project, teams, sprints, and epics set up, you can use the simpler script:

```powershell
.\create-all-tasks.ps1
```

Note: This script requires you to update the epic IDs in the script first.

## After Setup

### 1. Configure Board Columns
Navigate to Board Settings and configure these columns:
- Backlog
- To Do
- In Progress
- Code Review
- Testing
- Done

### 2. Assign Work Items
- Review all epics and tasks
- Assign tasks to team members
- Set priorities and effort estimates

### 3. Set Up CI/CD Pipeline
Follow the guide in `cicd-pipeline.md` to create the build and release pipelines.

### 4. Begin Sprint 0
- Start with foundation tasks
- Set up development environment
- Configure testing framework
- Create initial CI/CD pipeline

## Useful Commands

### View All Work Items
```powershell
az boards work-item query --wiql "SELECT [System.Id], [System.Title], [System.WorkItemType] FROM WorkItems WHERE [System.TeamProject] = 'CQRSCleanApi-Improvements'"
```

### View All Epics
```powershell
az boards work-item query --wiql "SELECT [System.Id], [System.Title] FROM WorkItems WHERE [System.WorkItemType] = 'Epic' AND [System.TeamProject] = 'CQRSCleanApi-Improvements'"
```

### View All Teams
```powershell
az devops team list --project "CQRSCleanApi-Improvements"
```

### View All Sprints
```powershell
az boards iteration project list --project "CQRSCleanApi-Improvements"
```

## Support

If you encounter issues:
1. Check the Azure DevOps documentation: https://docs.microsoft.com/en-us/azure/devops/
2. Review the error messages carefully
3. Use the `-WhatIf` flag to preview changes
4. Run the script in stages using skip flags

## Additional Resources

- [Azure DevOps Project Structure](azure-devops-project-structure.md)
- [Epics Documentation](epics.md)
- [Features Documentation](features.md)
- [User Stories Documentation](user-stories.md)
- [Tasks Documentation](tasks.md)
- [Sprint Plan](sprint-plan.md)
- [CI/CD Pipeline Guide](cicd-pipeline.md)
- [Implementation Roadmap](implementation-roadmap.md)
