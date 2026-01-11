# Azure DevOps AGILE Setup Guide

## Overview

This guide uses the **Agile process template** with the proper work item hierarchy:

```
Epic
 └─ Feature
     └─ User Story
         └─ Task
```

No more `[FEATURE]`, `[STORY]` prefixes needed!

## Quick Start

```powershell
cd "c:\Users\Dante Salvador\source\repos\CQRSCleanApi\plans"
.\Setup-AzureDevOps-Agile.ps1
```

## What Gets Created

### Proper Agile Hierarchy

**9 Epics** (high-level initiatives):
- Code Quality & Maintainability
- Security Implementation
- Monitoring & Observability
- Performance Optimization
- API Design & Usability
- Testing & Quality Assurance
- CI/CD & DevOps
- Documentation & Knowledge Sharing
- Advanced Features

**Multiple Features** under each Epic (major capabilities)

**Multiple User Stories** under each Feature (business requirements)

**Multiple Tasks** under each User Story (implementation work)

### Example Structure

```
Epic: Security Implementation
├── Feature: Authentication System
│   └── User Story: Implement JWT Authentication
│       ├── Task: Install JWT authentication packages (2h)
│       ├── Task: Configure JWT token generation (6h)
│       ├── Task: Implement token validation middleware (4h)
│       ├── Task: Create login endpoint (6h)
│       └── Task: Implement refresh token flow (8h)
│
├── Feature: Authorization Framework
│   └── User Story: Implement Role-Based Authorization
│       ├── Task: Define user roles and permissions (4h)
│       ├── Task: Create authorization policies (6h)
│       ├── Task: Implement role-based attributes (5h)
│       └── Task: Create role management endpoints (8h)
│
└── Feature: API Security Hardening
    └── User Story: Implement Rate Limiting
        ├── Task: Install rate limiting packages (2h)
        ├── Task: Configure rate limiting policies (4h)
        ├── Task: Add rate limit headers (2h)
        └── Task: Test rate limiting scenarios (3h)
```

## Prerequisites

1. **Azure CLI** - https://aka.ms/installazurecliwindows
2. **PowerShell 5.1+**
3. **Azure DevOps access** to tengtium-io organization

## Running the Script

### Full Setup (Recommended)

```powershell
.\Setup-AzureDevOps-Agile.ps1
```

### Dry Run First (See what would happen)

```powershell
.\Setup-AzureDevOps-Agile.ps1 -WhatIf
```

### Skip Already Created Items

```powershell
# If project and teams already exist
.\Setup-AzureDevOps-Agile.ps1 -SkipProjectCreation -SkipTeamCreation

# If only work items need to be created
.\Setup-AzureDevOps-Agile.ps1 -SkipProjectCreation -SkipTeamCreation -SkipSprintCreation
```

## Script Output

The script provides color-coded output:

- ✓ **Green**: Successful operations
- ⚠ **Yellow**: Warnings (items already exist - harmless)
- ✗ **Red**: Errors (script stops on critical errors)
- → **Cyan**: Current step
- **Magenta**: Section headers

Example output:
```
→ Creating Epic: Security Implementation
  ✓ Epic created
  ✓ Epic ID: 125

    → Creating Feature: Authentication System
      ✓ Feature ID: 126

        → Creating User Story: Implement JWT Authentication
          ✓ User Story ID: 127

            ✓ Task: Install JWT authentication packages (ID: 128, Effort: 2h)
            ✓ Task: Configure JWT token generation (ID: 129, Effort: 6h)
            ...
```

## What's Different from the Previous Script?

### Old Approach (Basic Template)
```
Epic
 └─ Task: [FEATURE] Authentication System
 └─ Task: [STORY] Implement JWT Auth
 └─ Task: [TECH] Configure middleware
```

### New Approach (Agile Template)
```
Epic
 └─ Feature: Authentication System
     └─ User Story: Implement JWT Auth
         └─ Task: Configure middleware
```

## Benefits of Agile Template

1. **Proper Hierarchy**: Native Epic → Feature → User Story → Task
2. **Better Filtering**: Filter by actual work item type, not prefixes
3. **Board Views**: Separate boards for Features, Stories, and Tasks
4. **Reporting**: Better burndown charts and velocity tracking
5. **Capacity Planning**: Assign story points to User Stories
6. **Sprint Planning**: Drag User Stories (not Tasks) into sprints
7. **Portfolio Management**: Roll up Features to Epics naturally

## Teams Created

1. **Architecture Team** - Design decisions
2. **Development Team** - Implementation
3. **DevOps Team** - CI/CD and infrastructure
4. **QA Team** - Testing and quality

## Sprints Created

All sprints start from next Monday:

- **Sprint 0** (1 week) - Foundation & Setup
- **Sprint 1** (2 weeks) - Code Cleanup & Security
- **Sprint 2** (2 weeks) - Monitoring & Observability
- **Sprint 3** (2 weeks) - Performance & Caching
- **Sprint 4** (2 weeks) - API Design & Usability
- **Sprint 5** (2 weeks) - Testing & Documentation

## Sample Work Items Included

The script creates a representative sample of work items for each epic:

- **Code Quality & Maintainability**: 3 Features, 4 User Stories, 11 Tasks
- **Security Implementation**: 3 Features, 3 User Stories, 15 Tasks
- **Monitoring & Observability**: 3 Features, 3 User Stories, 13 Tasks
- **CI/CD & DevOps**: 2 Features, 2 User Stories, 10 Tasks
- **Performance Optimization**: 2 Features, 2 User Stories, 11 Tasks
- **API Design & Usability**: 2 Features, 2 User Stories, 12 Tasks
- **Testing & Quality Assurance**: 2 Features, 2 User Stories, 14 Tasks
- **Documentation & Knowledge Sharing**: 1 Feature, 1 User Story, 4 Tasks
- **Advanced Features**: 1 Feature, 1 User Story, 4 Tasks

**Total: 9 Epics, 19 Features, 20 User Stories, 94 Tasks**

## After Setup

### 1. Review the Backlog

Navigate to: https://dev.azure.com/tengtium-io/CQRSCleanApi-Improvements/_backlogs/backlog

You'll see:
- Epic backlog view
- Feature backlog view
- User Story backlog view (with tasks)

### 2. Configure Board Columns

Board Settings → Columns:
- New
- Active
- Resolved
- Closed

Or customize to your workflow:
- To Do
- In Progress
- Code Review
- Testing
- Done

### 3. Sprint Planning

1. Go to Sprint Planning view
2. Drag **User Stories** (not tasks) into Sprint 0
3. Tasks automatically follow their parent stories
4. Set capacity for team members
5. Start the sprint

### 4. Assign Work

- Assign **User Stories** to developers
- Assign **Tasks** to specific team members
- Set **Effort** (hours) on tasks
- Set **Story Points** on user stories

### 5. Track Progress

- **Epic Progress**: Roll-up from features
- **Feature Progress**: Roll-up from stories
- **Story Progress**: Tracked by task completion
- **Sprint Burndown**: Based on task hours

## Useful Commands

### View All Work Items by Type

```powershell
# View Epics
az boards work-item query --wiql "SELECT [System.Id], [System.Title] FROM WorkItems WHERE [System.WorkItemType] = 'Epic'"

# View Features
az boards work-item query --wiql "SELECT [System.Id], [System.Title] FROM WorkItems WHERE [System.WorkItemType] = 'Feature'"

# View User Stories
az boards work-item query --wiql "SELECT [System.Id], [System.Title] FROM WorkItems WHERE [System.WorkItemType] = 'User Story'"

# View Tasks
az boards work-item query --wiql "SELECT [System.Id], [System.Title] FROM WorkItems WHERE [System.WorkItemType] = 'Task'"
```

### View Hierarchy

```powershell
# Show all work items with parent relationship
az boards work-item query --wiql "SELECT [System.Id], [System.Title], [System.WorkItemType], [System.Parent] FROM WorkItems ORDER BY [System.WorkItemType]"
```

## Troubleshooting

### Error: "Work item type 'Feature' is invalid"

**Cause**: Project not using Agile template

**Solution**:
1. Delete the project
2. Run script again (it will create with Agile template)
3. Or manually change process template in Project Settings

### Project Already Exists with Different Template

**Solution**:
```powershell
# Option 1: Use different project name
.\Setup-AzureDevOps-Agile.ps1 -ProjectName "CQRSCleanApi-Improvements-v2"

# Option 2: Delete existing project and recreate
# (Use web interface to delete)
```

### Rate Limiting Errors

The script includes delays, but if you still hit limits:

```powershell
# Create in stages
.\Setup-AzureDevOps-Agile.ps1 -SkipWorkItemCreation  # Create project structure first
# Wait a few minutes, then:
.\Setup-AzureDevOps-Agile.ps1 -SkipProjectCreation -SkipTeamCreation -SkipSprintCreation  # Create work items
```

## Extending the Script

To add more work items, edit the `$workItems` hashtable in the script:

```powershell
"Your Epic Name" = @{
    Description = "Epic description"
    Tags = "priority,category"
    Features = @{
        "Your Feature Name" = @{
            Description = "Feature description"
            UserStories = @{
                "Your Story Name" = @{
                    Description = "As a <role>, I want <goal>, so that <benefit>"
                    AcceptanceCriteria = "Criteria here"
                    Iteration = "Sprint 1"
                    Tasks = @(
                        @{Title="Task 1"; Effort=4},
                        @{Title="Task 2"; Effort=8}
                    )
                }
            }
        }
    }
}
```

## Best Practices

### Epic Level
- High-level business initiatives
- Span multiple sprints
- Owned by Product Owner/Architect

### Feature Level
- Major capabilities within an epic
- Deliverable increments of value
- Can span 1-3 sprints

### User Story Level
- Specific business requirements
- Follow "As a... I want... So that..." format
- Completed within one sprint
- 1-13 story points

### Task Level
- Technical implementation steps
- Estimated in hours
- Completed within days
- Assigned to specific developers

## Next Steps

1. **Review Structure**: Check the hierarchy makes sense
2. **Add More Details**: Update descriptions and acceptance criteria
3. **Estimate Stories**: Add story points to user stories
4. **Plan Sprint 0**: Move Sprint 0 stories to current iteration
5. **Set Up CI/CD**: Start with DevOps epic tasks
6. **Daily Standup**: Use task board for daily tracking

## Support

- **Azure DevOps Docs**: https://docs.microsoft.com/en-us/azure/devops/
- **Agile Process**: https://docs.microsoft.com/en-us/azure/devops/boards/work-items/guidance/agile-process

## Additional Files

- [Implementation Roadmap](implementation-roadmap.md)
- [CI/CD Pipeline Guide](cicd-pipeline.md)
- [Sprint Plan](sprint-plan.md)
- [Epics Details](epics.md)
- [Features Details](features.md)
- [User Stories Details](user-stories.md)
