# ============================================================================
# Azure DevOps Complete Project Setup Script - AGILE TEMPLATE
# Project: CQRSCleanApi-Improvements
# Organization: https://dev.azure.com/tengtium-io/
# ============================================================================
# This script creates a complete Agile project structure:
# 1. Project with Agile process template
# 2. Teams (Architecture, Development, DevOps, QA)
# 3. Sprints (Sprint 0-5)
# 4. 9 Epics
# 5. Features under each Epic
# 6. User Stories under each Feature
# 7. Tasks under each User Story
# ============================================================================

param(
    [string]$Organization = "https://dev.azure.com/tengtium-io",
    [string]$ProjectName = "CQRSCleanApi-Improvements",
    [string]$ProjectDescription = "Systematic improvements for CQRS Clean Architecture API",
    [switch]$SkipProjectCreation = $false,
    [switch]$SkipTeamCreation = $false,
    [switch]$SkipSprintCreation = $false,
    [switch]$SkipWorkItemCreation = $false,
    [switch]$WhatIf = $false
)

# ============================================================================
# Script Configuration
# ============================================================================

$ErrorActionPreference = "Stop"
$ProgressPreference = "Continue"

# Colors for output
$ColorSuccess = "Green"
$ColorWarning = "Yellow"
$ColorError = "Red"
$ColorInfo = "Cyan"
$ColorHeader = "Magenta"

# Track created items
$script:createdEpics = @{}
$script:createdFeatures = @{}
$script:createdUserStories = @{}

# Statistics
$script:stats = @{
    Epics = 0
    Features = 0
    UserStories = 0
    Tasks = 0
}

# ============================================================================
# Helper Functions
# ============================================================================

function Write-ColorOutput {
    param(
        [string]$Message,
        [string]$Color = "White",
        [switch]$NoNewline
    )
    if ($NoNewline) {
        Write-Host $Message -ForegroundColor $Color -NoNewline
    } else {
        Write-Host $Message -ForegroundColor $Color
    }
}

function Write-Header {
    param([string]$Message)
    Write-Host ""
    Write-ColorOutput "============================================================================" $ColorHeader
    Write-ColorOutput $Message $ColorHeader
    Write-ColorOutput "============================================================================" $ColorHeader
    Write-Host ""
}

function Write-Step {
    param([string]$Message)
    Write-ColorOutput "`n→ $Message" $ColorInfo
}

function Write-Success {
    param([string]$Message)
    Write-ColorOutput "  ✓ $Message" $ColorSuccess
}

function Write-Warning {
    param([string]$Message)
    Write-ColorOutput "  ⚠ $Message" $ColorWarning
}

function Write-ErrorMsg {
    param([string]$Message)
    Write-ColorOutput "  ✗ $Message" $ColorError
}

function Invoke-AzCommand {
    param(
        [string]$Command,
        [string]$SuccessMessage,
        [string]$ErrorMessage,
        [switch]$IgnoreError,
        [switch]$ReturnObject
    )

    if ($WhatIf) {
        Write-ColorOutput "  [WHAT-IF] Would execute: $Command" "DarkGray"
        return $null
    }

    try {
        $output = Invoke-Expression $Command 2>&1
        if ($LASTEXITCODE -eq 0 -or $IgnoreError) {
            if ($SuccessMessage) {
                Write-Success $SuccessMessage
            }
            if ($ReturnObject -and $output) {
                return ($output | ConvertFrom-Json)
            }
            return $output
        } else {
            if ($ErrorMessage) {
                Write-ErrorMsg $ErrorMessage
            }
            if (-not $IgnoreError) {
                throw "Command failed: $Command"
            }
            return $null
        }
    } catch {
        if ($IgnoreError) {
            Write-Warning "$ErrorMessage (ignored)"
            return $null
        } else {
            Write-ErrorMsg $ErrorMessage
            throw $_
        }
    }
}

# ============================================================================
# Main Script
# ============================================================================

Write-Header "Azure DevOps AGILE Project Setup"
Write-ColorOutput "Organization: $Organization" $ColorInfo
Write-ColorOutput "Project Name: $ProjectName" $ColorInfo
Write-ColorOutput "Process Template: Agile" $ColorInfo
Write-ColorOutput "WhatIf Mode: $WhatIf" $ColorInfo
Write-Host ""

# ============================================================================
# Step 1: Prerequisites
# ============================================================================

Write-Header "Step 1: Verifying Prerequisites"

Write-Step "Checking Azure CLI..."
try {
    $azVersion = az version --output json 2>&1 | ConvertFrom-Json
    Write-Success "Azure CLI version: $($azVersion.'azure-cli')"
} catch {
    Write-ErrorMsg "Azure CLI not installed. Install from: https://aka.ms/installazurecliwindows"
    exit 1
}

Write-Step "Checking Azure DevOps extension..."
$extensions = az extension list --output json | ConvertFrom-Json
$devOpsExt = $extensions | Where-Object { $_.name -eq "azure-devops" }

if ($devOpsExt) {
    Write-Success "Azure DevOps extension installed (v$($devOpsExt.version))"
} else {
    Write-Warning "Installing Azure DevOps extension..."
    az extension add --name azure-devops
    Write-Success "Extension installed"
}

# ============================================================================
# Step 2: Authentication
# ============================================================================

Write-Header "Step 2: Authentication"

Write-Step "Checking Azure login..."
try {
    $account = az account show --output json 2>&1 | ConvertFrom-Json
    Write-Success "Logged in as: $($account.user.name)"
} catch {
    Write-Warning "Not logged in. Opening browser..."
    az login
    Write-Success "Authentication successful"
}

Write-Step "Configuring defaults..."
az devops configure --defaults organization="$Organization" | Out-Null
Write-Success "Organization: $Organization"

# ============================================================================
# Step 3: Create Project
# ============================================================================

if (-not $SkipProjectCreation) {
    Write-Header "Step 3: Creating Project"

    Write-Step "Checking if project exists..."
    $existingProject = Invoke-AzCommand `
        -Command "az devops project show --project '$ProjectName' --output json 2>&1" `
        -IgnoreError `
        -ReturnObject

    if ($existingProject) {
        Write-Warning "Project already exists (ID: $($existingProject.id))"
    } else {
        Write-Step "Creating project with Agile template..."
        $newProject = Invoke-AzCommand `
            -Command "az devops project create --name '$ProjectName' --description '$ProjectDescription' --process Agile --source-control git --visibility private --output json" `
            -SuccessMessage "Project created successfully" `
            -ReturnObject

        if ($newProject) {
            Write-Success "Project ID: $($newProject.id)"
        }
    }

    az devops configure --defaults project="$ProjectName" | Out-Null
    Write-Success "Default project configured"
} else {
    Write-Header "Step 3: Skipping Project Creation"
    az devops configure --defaults project="$ProjectName" | Out-Null
    Write-Success "Using existing project"
}

# ============================================================================
# Step 4: Create Teams
# ============================================================================

if (-not $SkipTeamCreation) {
    Write-Header "Step 4: Creating Teams"

    $teams = @(
        @{Name="Architecture Team"; Description="High-level design decisions and patterns"},
        @{Name="Development Team"; Description="Implementation of features and tasks"},
        @{Name="DevOps Team"; Description="CI/CD pipeline and infrastructure"},
        @{Name="QA Team"; Description="Testing and quality assurance"}
    )

    foreach ($team in $teams) {
        Write-Step "Creating team: $($team.Name)..."
        Invoke-AzCommand `
            -Command "az devops team create --name '$($team.Name)' --description '$($team.Description)' --output json" `
            -SuccessMessage "$($team.Name) created" `
            -ErrorMessage "$($team.Name) may already exist" `
            -IgnoreError | Out-Null
    }
} else {
    Write-Header "Step 4: Skipping Team Creation"
}

# ============================================================================
# Step 5: Create Sprints
# ============================================================================

if (-not $SkipSprintCreation) {
    Write-Header "Step 5: Creating Sprints"

    # Calculate dates from next Monday
    $today = Get-Date
    $daysUntilMonday = (8 - [int]$today.DayOfWeek) % 7
    if ($daysUntilMonday -eq 0) { $daysUntilMonday = 7 }
    $nextMonday = $today.AddDays($daysUntilMonday)

    $sprints = @(
        @{Name="Sprint 0"; Duration=7; Description="Foundation and Setup"},
        @{Name="Sprint 1"; Duration=14; Description="Code Cleanup and Security"},
        @{Name="Sprint 2"; Duration=14; Description="Monitoring and Observability"},
        @{Name="Sprint 3"; Duration=14; Description="Performance and Caching"},
        @{Name="Sprint 4"; Duration=14; Description="API Design and Usability"},
        @{Name="Sprint 5"; Duration=14; Description="Testing and Documentation"}
    )

    $currentStart = $nextMonday

    foreach ($sprint in $sprints) {
        $startDate = $currentStart.ToString("yyyy-MM-dd")
        $endDate = $currentStart.AddDays($sprint.Duration - 1).ToString("yyyy-MM-dd")

        Write-Step "Creating $($sprint.Name) from $startDate to $endDate"
        Invoke-AzCommand `
            -Command "az boards iteration project create --name '$($sprint.Name)' --start-date '$startDate' --finish-date '$endDate' --output json" `
            -SuccessMessage "$($sprint.Name) created ($($sprint.Description))" `
            -ErrorMessage "$($sprint.Name) may already exist" `
            -IgnoreError | Out-Null

        $currentStart = $currentStart.AddDays($sprint.Duration)
    }
} else {
    Write-Header "Step 5: Skipping Sprint Creation"
}

# ============================================================================
# Step 6: Create Work Items (Epic → Feature → User Story → Task)
# ============================================================================

if (-not $SkipWorkItemCreation) {
    Write-Header "Step 6: Creating Work Items (Agile Hierarchy)"

    # Define the complete work item structure
    $workItems = @{
        "Code Quality and Maintainability" = @{
            Description = "Improve code organization, remove technical debt, and enhance maintainability"
            Tags = "high-priority,code-quality"
            Features = @{
                "Code Cleanup" = @{
                    Description = "Remove technical debt and improve code organization"
                    UserStories = @{
                        "Remove Commented Code" = @{
                            Description = "As a Developer, I want to remove all commented code blocks from codebase, so that code is cleaner and easier to maintain"
                            AcceptanceCriteria = "All commented code blocks removed; No TODO comments without associated work items; Code remains functional"
                            Iteration = "Sprint 1"
                            Tasks = @(
                                @{Title="Scan codebase for commented code"; Effort=4},
                                @{Title="Remove commented code blocks"; Effort=8},
                                @{Title="Update TODO comments to work items"; Effort=4}
                            )
                        }
                        "Standardize Code Formatting" = @{
                            Description = "As a Developer, I want to standardize code formatting across project, so that codebase is consistent and readable"
                            AcceptanceCriteria = "All code follows consistent formatting; EditorConfig configured; Automated formatting in CI"
                            Iteration = "Sprint 1"
                            Tasks = @(
                                @{Title="Configure .editorconfig file"; Effort=2},
                                @{Title="Format all existing code"; Effort=6},
                                @{Title="Add formatting check to CI"; Effort=3}
                            )
                        }
                    }
                }
                "Refactoring Large Components" = @{
                    Description = "Break down large classes and methods into smaller, focused components"
                    UserStories = @{
                        "Refactor Large Methods" = @{
                            Description = "As a Developer, I want to refactor methods exceeding 50 lines, so that code is more maintainable and testable"
                            AcceptanceCriteria = "No method exceeds 50 lines; Single responsibility maintained; Unit tests updated"
                            Iteration = "Sprint 1"
                            Tasks = @(
                                @{Title="Identify methods exceeding 50 lines"; Effort=4},
                                @{Title="Refactor methods into smaller functions"; Effort=12},
                                @{Title="Update unit tests"; Effort=6}
                            )
                        }
                    }
                }
                "Code Standards Implementation" = @{
                    Description = "Implement and enforce coding standards across the project"
                    UserStories = @{
                        "Configure Code Analysis" = @{
                            Description = "As a Developer, I want code analysis tools configured, so that code quality is automatically enforced"
                            AcceptanceCriteria = "StyleCop configured; Code analysis in CI; Quality gates enforced"
                            Iteration = "Sprint 0"
                            Tasks = @(
                                @{Title="Install and configure StyleCop"; Effort=3},
                                @{Title="Set up code analysis in CI"; Effort=4},
                                @{Title="Create code review checklist"; Effort=2}
                            )
                        }
                    }
                }
            }
        }

        "Security Implementation" = @{
            Description = "Implement comprehensive security measures to protect API and data"
            Tags = "high-priority,security"
            Features = @{
                "Authentication System" = @{
                    Description = "Implement JWT-based authentication for API access"
                    UserStories = @{
                        "Implement JWT Authentication" = @{
                            Description = "As a System Admin, I want JWT-based authentication implemented, so that only authorized users can access the API"
                            AcceptanceCriteria = "JWT tokens issued upon login; Tokens validated on each request; Refresh token mechanism implemented"
                            Iteration = "Sprint 1"
                            Tasks = @(
                                @{Title="Install JWT authentication packages"; Effort=2},
                                @{Title="Configure JWT token generation"; Effort=6},
                                @{Title="Implement token validation middleware"; Effort=4},
                                @{Title="Create login endpoint"; Effort=6},
                                @{Title="Implement refresh token flow"; Effort=8}
                            )
                        }
                    }
                }
                "Authorization Framework" = @{
                    Description = "Implement role-based access control (RBAC)"
                    UserStories = @{
                        "Implement Role-Based Authorization" = @{
                            Description = "As a System Admin, I want role-based access control, so that users can only access resources they're authorized for"
                            AcceptanceCriteria = "Role-based policies defined; Authorization attributes implemented; Permission validation enforced"
                            Iteration = "Sprint 2"
                            Tasks = @(
                                @{Title="Define user roles and permissions"; Effort=4},
                                @{Title="Create authorization policies"; Effort=6},
                                @{Title="Implement role-based attributes"; Effort=5},
                                @{Title="Create role management endpoints"; Effort=8}
                            )
                        }
                    }
                }
                "API Security Hardening" = @{
                    Description = "Implement additional security measures"
                    UserStories = @{
                        "Implement Rate Limiting" = @{
                            Description = "As a System Admin, I want rate limiting on endpoints, so that API is protected from abuse and DDoS"
                            AcceptanceCriteria = "Rate limiting configured per endpoint; Different limits for auth/anon users; Proper error responses"
                            Iteration = "Sprint 1"
                            Tasks = @(
                                @{Title="Install rate limiting packages"; Effort=2},
                                @{Title="Configure rate limiting policies"; Effort=4},
                                @{Title="Add rate limit headers"; Effort=2},
                                @{Title="Test rate limiting scenarios"; Effort=3}
                            )
                        }
                    }
                }
            }
        }

        "Monitoring and Observability" = @{
            Description = "Implement comprehensive logging, monitoring, and health checks"
            Tags = "high-priority,monitoring"
            Features = @{
                "Structured Logging" = @{
                    Description = "Implement comprehensive structured logging"
                    UserStories = @{
                        "Implement Structured Logging" = @{
                            Description = "As a Developer, I want structured logging throughout the application, so that logs are consistent, searchable, and analyzable"
                            AcceptanceCriteria = "All logs in JSON format; Correlation IDs for tracking; Log levels properly categorized; Sensitive data masked"
                            Iteration = "Sprint 2"
                            Tasks = @(
                                @{Title="Configure structured logging provider"; Effort=3},
                                @{Title="Implement correlation ID middleware"; Effort=4},
                                @{Title="Update all logging statements"; Effort=12},
                                @{Title="Add sensitive data masking"; Effort=6}
                            )
                        }
                    }
                }
                "Health Checks" = @{
                    Description = "Implement health checks for system components"
                    UserStories = @{
                        "Implement Health Checks" = @{
                            Description = "As a DevOps Engineer, I want health checks for system components, so that I can monitor system health and detect issues early"
                            AcceptanceCriteria = "Database connectivity check; External service checks; Overall health endpoint; Health dashboard"
                            Iteration = "Sprint 2"
                            Tasks = @(
                                @{Title="Add health check packages"; Effort=2},
                                @{Title="Implement database health check"; Effort=3},
                                @{Title="Create custom health checks"; Effort=5},
                                @{Title="Configure health check endpoints"; Effort=3}
                            )
                        }
                    }
                }
                "Application Metrics" = @{
                    Description = "Implement application performance metrics"
                    UserStories = @{
                        "Add Application Metrics" = @{
                            Description = "As a System Admin, I want to collect application performance metrics, so that I can monitor system performance and identify bottlenecks"
                            AcceptanceCriteria = "Request/response time metrics; Error rate tracking; Resource usage monitoring; Custom business metrics"
                            Iteration = "Sprint 2"
                            Tasks = @(
                                @{Title="Configure metrics collection"; Effort=4},
                                @{Title="Implement request metrics"; Effort=5},
                                @{Title="Add error tracking"; Effort=3},
                                @{Title="Create metrics dashboard"; Effort=6}
                            )
                        }
                    }
                }
            }
        }

        "CI-CD and DevOps" = @{
            Description = "Implement robust CI/CD pipeline with automated testing and deployment"
            Tags = "high-priority,infrastructure"
            Features = @{
                "Build Pipeline" = @{
                    Description = "Create comprehensive build pipeline"
                    UserStories = @{
                        "Create Build Pipeline" = @{
                            Description = "As a DevOps Engineer, I want an automated build pipeline, so that code is automatically built and validated on each commit"
                            AcceptanceCriteria = "Automated compilation; Code quality checks; Automated tests; Build artifacts generated"
                            Iteration = "Sprint 0"
                            Tasks = @(
                                @{Title="Create Azure DevOps build pipeline"; Effort=4},
                                @{Title="Configure build triggers"; Effort=2},
                                @{Title="Add code quality checks"; Effort=6},
                                @{Title="Integrate automated testing"; Effort=4}
                            )
                        }
                    }
                }
                "Release Pipeline" = @{
                    Description = "Create automated release pipeline"
                    UserStories = @{
                        "Create Release Pipeline" = @{
                            Description = "As a DevOps Engineer, I want an automated release pipeline, so that deployments are consistent and reliable"
                            AcceptanceCriteria = "Multi-environment deployment; Automated rollback; Deployment validation; Zero-downtime deployment"
                            Iteration = "Sprint 0"
                            Tasks = @(
                                @{Title="Create release pipeline"; Effort=6},
                                @{Title="Configure environment deployments"; Effort=8},
                                @{Title="Implement rollback mechanism"; Effort=6},
                                @{Title="Add deployment validation"; Effort=4}
                            )
                        }
                    }
                }
            }
        }

        "Performance Optimization" = @{
            Description = "Optimize API performance through caching, query optimization, and resource management"
            Tags = "medium-priority,performance"
            Features = @{
                "Caching Strategy" = @{
                    Description = "Implement multi-level caching strategy"
                    UserStories = @{
                        "Implement Caching" = @{
                            Description = "As a Developer, I want caching implemented, so that API performance is improved and database load reduced"
                            AcceptanceCriteria = "In-memory caching; Distributed caching; Cache invalidation; Performance monitoring"
                            Iteration = "Sprint 3"
                            Tasks = @(
                                @{Title="Implement in-memory caching"; Effort=6},
                                @{Title="Set up Redis distributed cache"; Effort=8},
                                @{Title="Implement cache invalidation strategy"; Effort=5},
                                @{Title="Add cache performance monitoring"; Effort=4}
                            )
                        }
                    }
                }
                "Database Optimization" = @{
                    Description = "Optimize database queries and access patterns"
                    UserStories = @{
                        "Optimize Database Queries" = @{
                            Description = "As a Developer, I want database queries optimized, so that API response times are improved"
                            AcceptanceCriteria = "N+1 problems fixed; Proper indexing; Connection pooling; Performance monitoring"
                            Iteration = "Sprint 3"
                            Tasks = @(
                                @{Title="Identify and fix N+1 queries"; Effort=8},
                                @{Title="Add database indexes"; Effort=6},
                                @{Title="Optimize connection pooling"; Effort=4},
                                @{Title="Set up query performance monitoring"; Effort=5}
                            )
                        }
                    }
                }
            }
        }

        "API Design and Usability" = @{
            Description = "Enhance API design with versioning, HATEOAS, and improved error responses"
            Tags = "medium-priority,api-design"
            Features = @{
                "API Versioning" = @{
                    Description = "Implement API versioning strategy"
                    UserStories = @{
                        "Implement API Versioning" = @{
                            Description = "As a Developer, I want API versioning implemented, so that API can evolve without breaking existing clients"
                            AcceptanceCriteria = "Versioning strategy defined; Multiple versions supported; Version deprecation policy; Documentation updated"
                            Iteration = "Sprint 4"
                            Tasks = @(
                                @{Title="Define versioning strategy"; Effort=3},
                                @{Title="Implement version routing"; Effort=8},
                                @{Title="Add version to all endpoints"; Effort=10},
                                @{Title="Document versioning approach"; Effort=4}
                            )
                        }
                    }
                }
                "HATEOAS Implementation" = @{
                    Description = "Implement Hypermedia as the Engine of Application State"
                    UserStories = @{
                        "Add HATEOAS Links" = @{
                            Description = "As an API Consumer, I want HATEOAS links in responses, so that API is self-documenting and discoverable"
                            AcceptanceCriteria = "Navigation links in responses; Resource discovery; Link relations standardized"
                            Iteration = "Sprint 4"
                            Tasks = @(
                                @{Title="Create HATEOAS link generator"; Effort=6},
                                @{Title="Add links to collection responses"; Effort=8},
                                @{Title="Add links to resource responses"; Effort=6},
                                @{Title="Test HATEOAS navigation"; Effort=4}
                            )
                        }
                    }
                }
            }
        }

        "Testing and Quality Assurance" = @{
            Description = "Implement comprehensive testing strategy"
            Tags = "medium-priority,testing"
            Features = @{
                "Unit Testing" = @{
                    Description = "Implement comprehensive unit testing framework"
                    UserStories = @{
                        "Add Unit Tests" = @{
                            Description = "As a Developer, I want comprehensive unit tests, so that code quality is maintained and regressions prevented"
                            AcceptanceCriteria = "Unit test coverage > 80%; Test-driven development practices; Automated test execution"
                            Iteration = "Sprint 5"
                            Tasks = @(
                                @{Title="Set up xUnit testing framework"; Effort=3},
                                @{Title="Write tests for domain layer"; Effort=16},
                                @{Title="Write tests for application layer"; Effort=20},
                                @{Title="Configure test coverage reporting"; Effort=4}
                            )
                        }
                    }
                }
                "Integration Testing" = @{
                    Description = "Implement integration tests for API endpoints"
                    UserStories = @{
                        "Add Integration Tests" = @{
                            Description = "As a QA Engineer, I want integration tests, so that system works correctly when components are integrated"
                            AcceptanceCriteria = "End-to-end API testing; Database integration; External service mocking; Test data management"
                            Iteration = "Sprint 5"
                            Tasks = @(
                                @{Title="Set up integration test framework"; Effort=5},
                                @{Title="Create test database setup"; Effort=6},
                                @{Title="Write API integration tests"; Effort=16},
                                @{Title="Configure test data management"; Effort=5}
                            )
                        }
                    }
                }
            }
        }

        "Documentation and Knowledge Sharing" = @{
            Description = "Create comprehensive documentation and knowledge sharing mechanisms"
            Tags = "low-priority,documentation"
            Features = @{
                "API Documentation" = @{
                    Description = "Create comprehensive API documentation"
                    UserStories = @{
                        "Create OpenAPI Documentation" = @{
                            Description = "As an API Consumer, I want comprehensive API documentation, so that I can easily understand and use the API"
                            AcceptanceCriteria = "Complete OpenAPI spec; Interactive documentation; Code examples; Authentication guide"
                            Iteration = "Sprint 5"
                            Tasks = @(
                                @{Title="Configure Swagger/OpenAPI"; Effort=3},
                                @{Title="Document all endpoints"; Effort=12},
                                @{Title="Add request/response examples"; Effort=8},
                                @{Title="Create authentication guide"; Effort=4}
                            )
                        }
                    }
                }
            }
        }

        "Advanced Features" = @{
            Description = "Implement advanced features like event sourcing and background jobs"
            Tags = "low-priority,advanced"
            Features = @{
                "Event Sourcing" = @{
                    Description = "Implement event sourcing pattern for audit trails"
                    UserStories = @{
                        "Implement Event Sourcing" = @{
                            Description = "As a Developer, I want event sourcing implemented, so that we have complete audit trails and can replay events"
                            AcceptanceCriteria = "Event store implemented; Event replay capability; Snapshot strategy; Event versioning"
                            Iteration = "Sprint 5"
                            Tasks = @(
                                @{Title="Design event store schema"; Effort=6},
                                @{Title="Implement event store"; Effort=12},
                                @{Title="Add event replay mechanism"; Effort=8},
                                @{Title="Implement snapshot strategy"; Effort=6}
                            )
                        }
                    }
                }
            }
        }
    }

    # Create work items with hierarchy
    Write-ColorOutput "`nCreating Epic → Feature → User Story → Task hierarchy..." $ColorInfo
    Write-Host ""

    foreach ($epicName in $workItems.Keys) {
        $epicData = $workItems[$epicName]

        Write-Step "Creating Epic: $epicName"

        # Create Epic
        $epic = Invoke-AzCommand `
            -Command "az boards work-item create --title '$epicName' --type 'Epic' --description '$($epicData.Description)' --fields 'System.Tags=$($epicData.Tags)' --output json" `
            -SuccessMessage "Epic created" `
            -ReturnObject

        if ($epic -and -not $WhatIf) {
            $script:createdEpics[$epicName] = $epic.id
            $script:stats.Epics++
            Write-Success "  Epic ID: $($epic.id)"

            # Create Features under this Epic
            foreach ($featureName in $epicData.Features.Keys) {
                $featureData = $epicData.Features[$featureName]

                Write-ColorOutput "    → Creating Feature: $featureName" "DarkCyan"

                $feature = Invoke-AzCommand `
                    -Command "az boards work-item create --title '$featureName' --type 'Feature' --description '$($featureData.Description)' --output json" `
                    -ReturnObject

                if ($feature) {
                    $script:stats.Features++

                    # Link Feature to Epic
                    Invoke-AzCommand `
                        -Command "az boards work-item relation add --id $($feature.id) --relation-type 'System.LinkTypes.Hierarchy-Reverse' --target-id $($epic.id) --output json" `
                        -IgnoreError | Out-Null

                    $featureKey = "$epicName::$featureName"
                    $script:createdFeatures[$featureKey] = $feature.id
                    Write-Success "      Feature ID: $($feature.id)"

                    # Create User Stories under this Feature
                    foreach ($storyName in $featureData.UserStories.Keys) {
                        $storyData = $featureData.UserStories[$storyName]

                        Write-ColorOutput "        → Creating User Story: $storyName" "DarkYellow"

                        $acceptanceCriteria = if ($storyData.AcceptanceCriteria) { "`n`nAcceptance Criteria:`n$($storyData.AcceptanceCriteria)" } else { "" }
                        $fullDescription = $storyData.Description + $acceptanceCriteria

                        $story = Invoke-AzCommand `
                            -Command "az boards work-item create --title '$storyName' --type 'User Story' --description '$fullDescription' --iteration '$($storyData.Iteration)' --output json" `
                            -ReturnObject

                        if ($story) {
                            $script:stats.UserStories++

                            # Link User Story to Feature
                            Invoke-AzCommand `
                                -Command "az boards work-item relation add --id $($story.id) --relation-type 'System.LinkTypes.Hierarchy-Reverse' --target-id $($feature.id) --output json" `
                                -IgnoreError | Out-Null

                            $storyKey = "$epicName::$featureName::$storyName"
                            $script:createdUserStories[$storyKey] = $story.id
                            Write-Success "          User Story ID: $($story.id)"

                            # Create Tasks under this User Story
                            foreach ($task in $storyData.Tasks) {
                                $taskObj = Invoke-AzCommand `
                                    -Command "az boards work-item create --title '$($task.Title)' --type 'Task' --iteration '$($storyData.Iteration)' --fields 'Microsoft.VSTS.Scheduling.RemainingWork=$($task.Effort)' --output json" `
                                    -ReturnObject

                                if ($taskObj) {
                                    $script:stats.Tasks++

                                    # Link Task to User Story
                                    Invoke-AzCommand `
                                        -Command "az boards work-item relation add --id $($taskObj.id) --relation-type 'System.LinkTypes.Hierarchy-Reverse' --target-id $($story.id) --output json" `
                                        -IgnoreError | Out-Null

                                    Write-Success "            Task: $($task.Title) (ID: $($taskObj.id), Effort: $($task.Effort)h)"

                                    # Small delay to avoid throttling
                                    Start-Sleep -Milliseconds 200
                                }
                            }
                        }
                    }
                }
            }
        }

        Write-Host ""
    }
} else {
    Write-Header "Step 6: Skipping Work Item Creation"
}

# ============================================================================
# Summary
# ============================================================================

Write-Header "Setup Complete!"

Write-ColorOutput "`nProject Summary:" $ColorInfo
Write-Success "Organization: $Organization"
Write-Success "Project: $ProjectName"
Write-Success "Process Template: Agile"
Write-Success "Project URL: $Organization/$ProjectName"

if (-not $SkipWorkItemCreation -and -not $WhatIf) {
    Write-ColorOutput "`nWork Items Created:" $ColorInfo
    Write-Success "Epics: $($script:stats.Epics)"
    Write-Success "Features: $($script:stats.Features)"
    Write-Success "User Stories: $($script:stats.UserStories)"
    Write-Success "Tasks: $($script:stats.Tasks)"
    Write-Success "Total: $($script:stats.Epics + $script:stats.Features + $script:stats.UserStories + $script:stats.Tasks)"
}

Write-ColorOutput "`nNext Steps:" $ColorInfo
Write-ColorOutput "1. Navigate to: $Organization/$ProjectName/_boards" "White"
Write-ColorOutput "2. Review the Agile hierarchy (Epic to Feature to User Story to Task)" "White"
Write-ColorOutput "3. Configure board columns" "White"
Write-ColorOutput "4. Assign work items to team members" "White"
Write-ColorOutput "5. Begin Sprint 0 with CI/CD setup" "White"

Write-ColorOutput "`nQuick Links:" $ColorInfo
Write-ColorOutput "  Boards:    $Organization/$ProjectName/_boards/board" "Cyan"
Write-ColorOutput "  Backlogs:  $Organization/$ProjectName/_backlogs/backlog" "Cyan"
Write-ColorOutput "  Sprints:   $Organization/$ProjectName/_sprints" "Cyan"
Write-ColorOutput "  Repos:     $Organization/$ProjectName/_git" "Cyan"
Write-ColorOutput "  Pipelines: $Organization/$ProjectName/_build" "Cyan"

Write-Host ""
Write-ColorOutput "============================================================================" $ColorHeader
Write-ColorOutput "Agile project setup completed successfully!" $ColorSuccess
Write-ColorOutput "============================================================================" $ColorHeader
Write-Host ""
