# ============================================================================
# Azure DevOps Complete Project Setup Script
# Project: CQRSCleanApi-Improvements
# Organization: https://dev.azure.com/tengtium-io/
# ============================================================================
# This script will:
# 1. Authenticate with Azure and Azure DevOps
# 2. Create the project (or verify it exists)
# 3. Create teams
# 4. Create sprints/iterations
# 5. Create all 9 epics
# 6. Create all 90 tasks (10 per epic) with proper linking
# 7. Configure default settings
# ============================================================================

param(
    [string]$Organization = "https://dev.azure.com/tengtium-io",
    [string]$ProjectName = "CQRSCleanApi-Improvements",
    [string]$ProjectDescription = "Systematic improvements for CQRS Clean Architecture API",
    [switch]$SkipProjectCreation = $false,
    [switch]$SkipTeamCreation = $false,
    [switch]$SkipSprintCreation = $false,
    [switch]$SkipEpicCreation = $false,
    [switch]$SkipTaskCreation = $false,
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

function Write-Error {
    param([string]$Message)
    Write-ColorOutput "  ✗ $Message" $ColorError
}

function Invoke-AzureDevOpsCommand {
    param(
        [string]$Command,
        [string]$SuccessMessage,
        [string]$ErrorMessage,
        [switch]$IgnoreError
    )

    if ($WhatIf) {
        Write-ColorOutput "  [WHAT-IF] Would execute: $Command" "DarkGray"
        return $null
    }

    try {
        $result = Invoke-Expression $Command 2>&1
        if ($LASTEXITCODE -eq 0 -or $IgnoreError) {
            if ($SuccessMessage) {
                Write-Success $SuccessMessage
            }
            return $result
        } else {
            if ($ErrorMessage) {
                Write-Error $ErrorMessage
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
            Write-Error $ErrorMessage
            throw $_
        }
    }
}

# ============================================================================
# Main Script
# ============================================================================

Write-Header "Azure DevOps Complete Project Setup"
Write-ColorOutput "Organization: $Organization" $ColorInfo
Write-ColorOutput "Project Name: $ProjectName" $ColorInfo
Write-ColorOutput "WhatIf Mode: $WhatIf" $ColorInfo
Write-Host ""

# ============================================================================
# Step 1: Verify Prerequisites
# ============================================================================

Write-Header "Step 1: Verifying Prerequisites"

Write-Step "Checking Azure CLI installation..."
try {
    $azVersion = az version --output json 2>&1 | ConvertFrom-Json
    Write-Success "Azure CLI version: $($azVersion.'azure-cli')"
} catch {
    Write-Error "Azure CLI is not installed. Please install from: https://aka.ms/installazurecliwindows"
    exit 1
}

Write-Step "Checking Azure DevOps extension..."
try {
    $extensions = az extension list --output json | ConvertFrom-Json
    $devOpsExt = $extensions | Where-Object { $_.name -eq "azure-devops" }

    if ($devOpsExt) {
        Write-Success "Azure DevOps extension is installed (version: $($devOpsExt.version))"
    } else {
        Write-Warning "Azure DevOps extension not found. Installing..."
        az extension add --name azure-devops
        Write-Success "Azure DevOps extension installed"
    }
} catch {
    Write-Error "Failed to check/install Azure DevOps extension"
    throw $_
}

# ============================================================================
# Step 2: Authentication
# ============================================================================

Write-Header "Step 2: Azure Authentication"

Write-Step "Checking Azure login status..."
try {
    $account = az account show --output json 2>&1 | ConvertFrom-Json
    Write-Success "Already logged in as: $($account.user.name)"
} catch {
    Write-Warning "Not logged in. Opening browser for authentication..."
    az login
    Write-Success "Successfully authenticated"
}

Write-Step "Configuring default organization..."
Invoke-AzureDevOpsCommand `
    -Command "az devops configure --defaults organization='$Organization'" `
    -SuccessMessage "Default organization configured: $Organization"

# ============================================================================
# Step 3: Create or Verify Project
# ============================================================================

if (-not $SkipProjectCreation) {
    Write-Header "Step 3: Creating Project"

    Write-Step "Checking if project already exists..."
    $existingProject = Invoke-AzureDevOpsCommand `
        -Command "az devops project show --project '$ProjectName' --output json 2>&1" `
        -IgnoreError

    if ($existingProject) {
        $projectData = $existingProject | ConvertFrom-Json
        Write-Warning "Project already exists (ID: $($projectData.id))"
    } else {
        Write-Step "Creating new project: $ProjectName..."
        $newProject = Invoke-AzureDevOpsCommand `
            -Command "az devops project create --name '$ProjectName' --description '$ProjectDescription' --process Agile --source-control git --visibility private --output json" `
            -SuccessMessage "Project created successfully"

        if ($newProject) {
            $projectData = $newProject | ConvertFrom-Json
            Write-Success "Project ID: $($projectData.id)"
        }
    }

    Write-Step "Configuring default project..."
    Invoke-AzureDevOpsCommand `
        -Command "az devops configure --defaults project='$ProjectName'" `
        -SuccessMessage "Default project configured: $ProjectName"
} else {
    Write-Header "Step 3: Skipping Project Creation"
    Write-Step "Configuring default project..."
    Invoke-AzureDevOpsCommand `
        -Command "az devops configure --defaults project='$ProjectName'" `
        -SuccessMessage "Default project configured: $ProjectName"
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
        Invoke-AzureDevOpsCommand `
            -Command "az devops team create --name '$($team.Name)' --description '$($team.Description)' --output json" `
            -SuccessMessage "$($team.Name) created" `
            -ErrorMessage "$($team.Name) may already exist" `
            -IgnoreError
    }
} else {
    Write-Header "Step 4: Skipping Team Creation"
}

# ============================================================================
# Step 5: Create Sprints (Iterations)
# ============================================================================

if (-not $SkipSprintCreation) {
    Write-Header "Step 5: Creating Sprints"

    # Calculate dates starting from next Monday
    $today = Get-Date
    $daysUntilMonday = (8 - [int]$today.DayOfWeek) % 7
    if ($daysUntilMonday -eq 0) { $daysUntilMonday = 7 }
    $nextMonday = $today.AddDays($daysUntilMonday)

    $sprints = @(
        @{Name="Sprint 0"; Duration=7; Description="Foundation & Setup"},
        @{Name="Sprint 1"; Duration=14; Description="Code Cleanup & Security"},
        @{Name="Sprint 2"; Duration=14; Description="Monitoring & Observability"},
        @{Name="Sprint 3"; Duration=14; Description="Performance & Caching"},
        @{Name="Sprint 4"; Duration=14; Description="API Design & Usability"},
        @{Name="Sprint 5"; Duration=14; Description="Testing & Documentation"}
    )

    $currentStart = $nextMonday

    foreach ($sprint in $sprints) {
        $startDate = $currentStart.ToString("yyyy-MM-dd")
        $endDate = $currentStart.AddDays($sprint.Duration - 1).ToString("yyyy-MM-dd")

        Write-Step "Creating $($sprint.Name) ($startDate to $endDate)..."
        Invoke-AzureDevOpsCommand `
            -Command "az boards iteration project create --name '$($sprint.Name)' --start-date '$startDate' --finish-date '$endDate' --output json" `
            -SuccessMessage "$($sprint.Name) created ($($sprint.Description))" `
            -ErrorMessage "$($sprint.Name) may already exist" `
            -IgnoreError

        $currentStart = $currentStart.AddDays($sprint.Duration)
    }
} else {
    Write-Header "Step 5: Skipping Sprint Creation"
}

# ============================================================================
# Step 6: Create Epics
# ============================================================================

if (-not $SkipEpicCreation) {
    Write-Header "Step 6: Creating Epics"

    $epics = @(
        @{Title="Code Quality & Maintainability"; Description="Improve code organization, remove technical debt, and enhance maintainability"; Tags="high-priority,code-quality"},
        @{Title="Security Implementation"; Description="Implement comprehensive security measures to protect API and data"; Tags="high-priority,security"},
        @{Title="Monitoring & Observability"; Description="Implement comprehensive logging, monitoring, and health checks"; Tags="high-priority,monitoring"},
        @{Title="Performance Optimization"; Description="Optimize API performance through caching, query optimization, and resource management"; Tags="medium-priority,performance"},
        @{Title="API Design & Usability"; Description="Enhance API design with versioning, HATEOAS, and improved error responses"; Tags="medium-priority,api-design"},
        @{Title="Testing & Quality Assurance"; Description="Implement comprehensive testing strategy including unit, integration, and end-to-end tests"; Tags="medium-priority,testing"},
        @{Title="CI/CD & DevOps"; Description="Implement robust CI/CD pipeline with automated testing and deployment"; Tags="high-priority,infrastructure"},
        @{Title="Documentation & Knowledge Sharing"; Description="Create comprehensive documentation and knowledge sharing mechanisms"; Tags="low-priority,documentation"},
        @{Title="Advanced Features"; Description="Implement advanced features like event sourcing, background jobs, and feature flags"; Tags="low-priority,advanced"}
    )

    $script:createdEpics = @{}

    foreach ($epic in $epics) {
        Write-Step "Creating Epic: $($epic.Title)..."

        $result = Invoke-AzureDevOpsCommand `
            -Command "az boards work-item create --title '$($epic.Title)' --type 'Epic' --description '$($epic.Description)' --fields 'System.Tags=$($epic.Tags)' --output json" `
            -SuccessMessage "Epic created: $($epic.Title)"

        if ($result -and -not $WhatIf) {
            $epicData = $result | ConvertFrom-Json
            $script:createdEpics[$epic.Title] = $epicData.id
            Write-Success "  Epic ID: $($epicData.id)"
        }
    }

    Write-Host ""
    Write-Success "Total Epics Created: $($script:createdEpics.Count)"
} else {
    Write-Header "Step 6: Skipping Epic Creation"

    # If skipping creation, we need to fetch existing epic IDs
    Write-Step "Fetching existing Epic IDs..."

    $script:createdEpics = @{
        "Code Quality & Maintainability" = 782
        "Security Implementation" = 783
        "Monitoring & Observability" = 784
        "Performance Optimization" = 785
        "API Design & Usability" = 786
        "Testing & Quality Assurance" = 787
        "CI/CD & DevOps" = 788
        "Documentation & Knowledge Sharing" = 789
        "Advanced Features" = 790
    }

    Write-Success "Using existing Epic IDs from progress document"
}

# ============================================================================
# Step 7: Create Tasks for Each Epic
# ============================================================================

if (-not $SkipTaskCreation) {
    Write-Header "Step 7: Creating Tasks for Each Epic"

    # Define all tasks by epic (10 tasks per epic = 90 total)
    $tasksByEpic = @{
        "Code Quality & Maintainability" = @(
            @{Title="[FEATURE] Code Organization & Structure"; Description="Improve the overall code organization and structure following clean architecture principles"; Tags="feature,architecture,sprint-1"; Iteration="Sprint 1"},
            @{Title="[FEATURE] Technical Debt Reduction"; Description="Identify and reduce technical debt in the codebase"; Tags="feature,development,sprint-1"; Iteration="Sprint 1"},
            @{Title="[FEATURE] Code Standards Implementation"; Description="Implement consistent coding standards across the project"; Tags="feature,development,sprint-1"; Iteration="Sprint 1"},
            @{Title="[STORY] Refactor Command Handlers"; Description="Refactor command handlers to follow best practices and CQRS principles"; Tags="user-story,development,sprint-1"; Iteration="Sprint 1"},
            @{Title="[STORY] Refactor Query Handlers"; Description="Refactor query handlers to follow best practices and CQRS principles"; Tags="user-story,development,sprint-1"; Iteration="Sprint 1"},
            @{Title="[STORY] Implement Repository Pattern"; Description="Implement proper repository pattern for data access abstraction"; Tags="user-story,development,sprint-1"; Iteration="Sprint 1"},
            @{Title="[STORY] Add Unit Tests for Business Logic"; Description="Add comprehensive unit tests for all business logic"; Tags="user-story,qa,sprint-1"; Iteration="Sprint 1"},
            @{Title="[TECH] Configure Code Analysis Tools"; Description="Configure StyleCop, SonarQube, and other code analysis tools"; Tags="tech,devops,sprint-0"; Iteration="Sprint 0"},
            @{Title="[TECH] Set Up Code Coverage Reporting"; Description="Set up code coverage reporting with minimum thresholds"; Tags="tech,devops,sprint-0"; Iteration="Sprint 0"},
            @{Title="[DOC] Document Coding Standards"; Description="Create comprehensive documentation for coding standards"; Tags="doc,architecture,sprint-5"; Iteration="Sprint 5"}
        )
        "Security Implementation" = @(
            @{Title="[FEATURE] Authentication & Authorization"; Description="Implement comprehensive JWT authentication and authorization system"; Tags="feature,security,sprint-1"; Iteration="Sprint 1"},
            @{Title="[FEATURE] Input Validation & Sanitization"; Description="Implement input validation and sanitization across all endpoints"; Tags="feature,security,sprint-1"; Iteration="Sprint 1"},
            @{Title="[FEATURE] API Security Headers"; Description="Add security headers (HSTS, CSP, X-Frame-Options, etc.)"; Tags="feature,security,sprint-1"; Iteration="Sprint 1"},
            @{Title="[STORY] Implement JWT Authentication"; Description="Implement JWT-based authentication with refresh tokens"; Tags="user-story,development,sprint-1"; Iteration="Sprint 1"},
            @{Title="[STORY] Add Role-Based Access Control"; Description="Add RBAC with roles and permissions"; Tags="user-story,development,sprint-1"; Iteration="Sprint 1"},
            @{Title="[STORY] Secure API Endpoints"; Description="Secure all API endpoints with proper authorization"; Tags="user-story,development,sprint-1"; Iteration="Sprint 1"},
            @{Title="[STORY] Implement Rate Limiting"; Description="Implement rate limiting to prevent API abuse"; Tags="user-story,development,sprint-1"; Iteration="Sprint 1"},
            @{Title="[TECH] Configure Security Headers"; Description="Configure security headers in middleware pipeline"; Tags="tech,devops,sprint-1"; Iteration="Sprint 1"},
            @{Title="[TECH] Set Up Security Scanning"; Description="Set up automated security scanning in CI/CD pipeline"; Tags="tech,devops,sprint-0"; Iteration="Sprint 0"},
            @{Title="[DOC] Document Security Architecture"; Description="Document security architecture and best practices"; Tags="doc,architecture,sprint-5"; Iteration="Sprint 5"}
        )
        "Monitoring & Observability" = @(
            @{Title="[FEATURE] Application Logging"; Description="Implement comprehensive structured logging"; Tags="feature,devops,sprint-2"; Iteration="Sprint 2"},
            @{Title="[FEATURE] Performance Monitoring"; Description="Implement performance monitoring with Application Insights"; Tags="feature,devops,sprint-2"; Iteration="Sprint 2"},
            @{Title="[FEATURE] Health Checks"; Description="Implement health checks for all dependencies"; Tags="feature,devops,sprint-2"; Iteration="Sprint 2"},
            @{Title="[STORY] Implement Structured Logging"; Description="Implement structured logging with Serilog and correlation IDs"; Tags="user-story,development,sprint-2"; Iteration="Sprint 2"},
            @{Title="[STORY] Add Performance Metrics"; Description="Add custom performance metrics collection"; Tags="user-story,development,sprint-2"; Iteration="Sprint 2"},
            @{Title="[STORY] Create Health Check Endpoints"; Description="Create /health and /ready endpoints with dependency checks"; Tags="user-story,development,sprint-2"; Iteration="Sprint 2"},
            @{Title="[STORY] Set Up Alerting"; Description="Set up alerting for critical issues and failures"; Tags="user-story,devops,sprint-2"; Iteration="Sprint 2"},
            @{Title="[TECH] Configure Log Aggregation"; Description="Configure log aggregation with Azure Log Analytics"; Tags="tech,devops,sprint-2"; Iteration="Sprint 2"},
            @{Title="[TECH] Set Up Monitoring Dashboard"; Description="Set up monitoring dashboard with Application Insights"; Tags="tech,devops,sprint-2"; Iteration="Sprint 2"},
            @{Title="[DOC] Document Monitoring Procedures"; Description="Document monitoring and troubleshooting procedures"; Tags="doc,devops,sprint-5"; Iteration="Sprint 5"}
        )
        "Performance Optimization" = @(
            @{Title="[FEATURE] Caching Implementation"; Description="Implement multi-level caching strategy"; Tags="feature,development,sprint-3"; Iteration="Sprint 3"},
            @{Title="[FEATURE] Database Optimization"; Description="Optimize database queries and add proper indexing"; Tags="feature,development,sprint-3"; Iteration="Sprint 3"},
            @{Title="[FEATURE] Response Time Improvement"; Description="Improve API response times through various optimizations"; Tags="feature,development,sprint-3"; Iteration="Sprint 3"},
            @{Title="[STORY] Implement Redis Caching"; Description="Implement Redis caching for frequently accessed data"; Tags="user-story,development,sprint-3"; Iteration="Sprint 3"},
            @{Title="[STORY] Optimize Database Queries"; Description="Optimize slow queries and eliminate N+1 problems"; Tags="user-story,development,sprint-3"; Iteration="Sprint 3"},
            @{Title="[STORY] Add Response Compression"; Description="Add Gzip/Brotli response compression"; Tags="user-story,development,sprint-3"; Iteration="Sprint 3"},
            @{Title="[STORY] Implement Async Processing"; Description="Implement async processing for long-running operations"; Tags="user-story,development,sprint-3"; Iteration="Sprint 3"},
            @{Title="[TECH] Configure Caching Strategy"; Description="Configure caching policies and invalidation strategies"; Tags="tech,devops,sprint-3"; Iteration="Sprint 3"},
            @{Title="[TECH] Set Up Performance Testing"; Description="Set up automated performance testing with load tests"; Tags="tech,qa,sprint-3"; Iteration="Sprint 3"},
            @{Title="[DOC] Document Performance Guidelines"; Description="Document performance guidelines and best practices"; Tags="doc,architecture,sprint-5"; Iteration="Sprint 5"}
        )
        "API Design & Usability" = @(
            @{Title="[FEATURE] API Versioning"; Description="Implement API versioning strategy"; Tags="feature,architecture,sprint-4"; Iteration="Sprint 4"},
            @{Title="[FEATURE] HATEOAS Implementation"; Description="Implement HATEOAS for discoverable APIs"; Tags="feature,development,sprint-4"; Iteration="Sprint 4"},
            @{Title="[FEATURE] Error Response Standardization"; Description="Standardize error responses using ProblemDetails"; Tags="feature,development,sprint-4"; Iteration="Sprint 4"},
            @{Title="[STORY] Implement API Versioning"; Description="Implement versioning for all API endpoints"; Tags="user-story,development,sprint-4"; Iteration="Sprint 4"},
            @{Title="[STORY] Add HATEOAS Links"; Description="Add HATEOAS navigation links to API responses"; Tags="user-story,development,sprint-4"; Iteration="Sprint 4"},
            @{Title="[STORY] Standardize Error Responses"; Description="Standardize error response format across all endpoints"; Tags="user-story,development,sprint-4"; Iteration="Sprint 4"},
            @{Title="[STORY] Create API Documentation"; Description="Create comprehensive Swagger/OpenAPI documentation"; Tags="user-story,doc,sprint-4"; Iteration="Sprint 4"},
            @{Title="[TECH] Set Up API Testing"; Description="Set up automated API testing with Postman/Newman"; Tags="tech,qa,sprint-4"; Iteration="Sprint 4"},
            @{Title="[TECH] Configure API Gateway"; Description="Configure API gateway for routing and transformation"; Tags="tech,devops,sprint-4"; Iteration="Sprint 4"},
            @{Title="[DOC] Document API Design Principles"; Description="Document API design principles and standards"; Tags="doc,architecture,sprint-5"; Iteration="Sprint 5"}
        )
        "Testing & Quality Assurance" = @(
            @{Title="[FEATURE] Unit Testing Framework"; Description="Implement comprehensive xUnit testing framework"; Tags="feature,qa,sprint-5"; Iteration="Sprint 5"},
            @{Title="[FEATURE] Integration Testing"; Description="Implement integration testing with WebApplicationFactory"; Tags="feature,qa,sprint-5"; Iteration="Sprint 5"},
            @{Title="[FEATURE] End-to-End Testing"; Description="Implement E2E testing with SpecFlow"; Tags="feature,qa,sprint-5"; Iteration="Sprint 5"},
            @{Title="[STORY] Add Unit Tests for Commands"; Description="Add unit tests for all CQRS command handlers"; Tags="user-story,qa,sprint-5"; Iteration="Sprint 5"},
            @{Title="[STORY] Add Unit Tests for Queries"; Description="Add unit tests for all CQRS query handlers"; Tags="user-story,qa,sprint-5"; Iteration="Sprint 5"},
            @{Title="[STORY] Implement Integration Tests"; Description="Implement integration tests for all API endpoints"; Tags="user-story,qa,sprint-5"; Iteration="Sprint 5"},
            @{Title="[STORY] Create E2E Test Scenarios"; Description="Create end-to-end test scenarios for user journeys"; Tags="user-story,qa,sprint-5"; Iteration="Sprint 5"},
            @{Title="[TECH] Configure Test Automation"; Description="Configure automated test execution in CI/CD"; Tags="tech,devops,sprint-5"; Iteration="Sprint 5"},
            @{Title="[TECH] Set Up Test Reporting"; Description="Set up test reporting and code coverage dashboards"; Tags="tech,devops,sprint-5"; Iteration="Sprint 5"},
            @{Title="[DOC] Document Testing Strategy"; Description="Document comprehensive testing strategy"; Tags="doc,qa,sprint-5"; Iteration="Sprint 5"}
        )
        "CI/CD & DevOps" = @(
            @{Title="[FEATURE] Build Pipeline"; Description="Create comprehensive build pipeline with quality gates"; Tags="feature,devops,sprint-0"; Iteration="Sprint 0"},
            @{Title="[FEATURE] Release Pipeline"; Description="Create automated release pipeline for multiple environments"; Tags="feature,devops,sprint-0"; Iteration="Sprint 0"},
            @{Title="[FEATURE] Infrastructure as Code"; Description="Implement IaC using ARM templates or Bicep"; Tags="feature,devops,sprint-0"; Iteration="Sprint 0"},
            @{Title="[STORY] Create Build Pipeline"; Description="Create build pipeline with compile, test, and package steps"; Tags="user-story,devops,sprint-0"; Iteration="Sprint 0"},
            @{Title="[STORY] Create Release Pipeline"; Description="Create release pipeline with Dev, Staging, and Prod environments"; Tags="user-story,devops,sprint-0"; Iteration="Sprint 0"},
            @{Title="[STORY] Implement IaC"; Description="Implement infrastructure as code for all Azure resources"; Tags="user-story,devops,sprint-0"; Iteration="Sprint 0"},
            @{Title="[STORY] Set Up Automated Deployment"; Description="Set up blue-green or canary deployment strategy"; Tags="user-story,devops,sprint-0"; Iteration="Sprint 0"},
            @{Title="[TECH] Configure CI/CD Pipeline"; Description="Configure complete CI/CD pipeline with all gates"; Tags="tech,devops,sprint-0"; Iteration="Sprint 0"},
            @{Title="[TECH] Set Up Pipeline Monitoring"; Description="Set up monitoring for CI/CD pipeline health"; Tags="tech,devops,sprint-0"; Iteration="Sprint 0"},
            @{Title="[DOC] Document Deployment Process"; Description="Document deployment process and rollback procedures"; Tags="doc,devops,sprint-5"; Iteration="Sprint 5"}
        )
        "Documentation & Knowledge Sharing" = @(
            @{Title="[FEATURE] Technical Documentation"; Description="Create comprehensive technical documentation"; Tags="feature,doc,sprint-5"; Iteration="Sprint 5"},
            @{Title="[FEATURE] API Documentation"; Description="Create detailed API documentation with examples"; Tags="feature,doc,sprint-5"; Iteration="Sprint 5"},
            @{Title="[FEATURE] Architecture Documentation"; Description="Create architecture documentation with diagrams"; Tags="feature,doc,sprint-5"; Iteration="Sprint 5"},
            @{Title="[STORY] Create Technical Guides"; Description="Create setup, development, and troubleshooting guides"; Tags="user-story,doc,sprint-5"; Iteration="Sprint 5"},
            @{Title="[STORY] Document API Endpoints"; Description="Document all API endpoints with request/response examples"; Tags="user-story,doc,sprint-5"; Iteration="Sprint 5"},
            @{Title="[STORY] Create Architecture Diagrams"; Description="Create C4 model architecture diagrams"; Tags="user-story,doc,sprint-5"; Iteration="Sprint 5"},
            @{Title="[STORY] Set Up Knowledge Base"; Description="Set up Azure DevOps Wiki for team knowledge base"; Tags="user-story,doc,sprint-5"; Iteration="Sprint 5"},
            @{Title="[TECH] Configure Documentation Site"; Description="Configure DocFX or similar for documentation site"; Tags="tech,devops,sprint-5"; Iteration="Sprint 5"},
            @{Title="[TECH] Set Up Wiki"; Description="Set up and configure Azure DevOps Wiki"; Tags="tech,devops,sprint-5"; Iteration="Sprint 5"},
            @{Title="[DOC] Create Documentation Standards"; Description="Create documentation standards and templates"; Tags="doc,architecture,sprint-5"; Iteration="Sprint 5"}
        )
        "Advanced Features" = @(
            @{Title="[FEATURE] Event Sourcing"; Description="Implement event sourcing pattern for audit trails"; Tags="feature,architecture,sprint-5"; Iteration="Sprint 5"},
            @{Title="[FEATURE] Background Jobs"; Description="Implement background job processing with Hangfire"; Tags="feature,development,sprint-5"; Iteration="Sprint 5"},
            @{Title="[FEATURE] Feature Flags"; Description="Implement feature flag system for gradual rollout"; Tags="feature,development,sprint-5"; Iteration="Sprint 5"},
            @{Title="[STORY] Implement Event Sourcing"; Description="Implement event sourcing for critical aggregates"; Tags="user-story,development,sprint-5"; Iteration="Sprint 5"},
            @{Title="[STORY] Add Background Job Processing"; Description="Add background job processing for async operations"; Tags="user-story,development,sprint-5"; Iteration="Sprint 5"},
            @{Title="[STORY] Implement Feature Flags"; Description="Implement feature flags with configuration"; Tags="user-story,development,sprint-5"; Iteration="Sprint 5"},
            @{Title="[STORY] Create Event Store"; Description="Create event store implementation"; Tags="user-story,development,sprint-5"; Iteration="Sprint 5"},
            @{Title="[TECH] Configure Event Bus"; Description="Configure event bus (Azure Service Bus or RabbitMQ)"; Tags="tech,devops,sprint-5"; Iteration="Sprint 5"},
            @{Title="[TECH] Set Up Job Queue"; Description="Set up job queue and monitoring"; Tags="tech,devops,sprint-5"; Iteration="Sprint 5"},
            @{Title="[DOC] Document Advanced Features"; Description="Document advanced features architecture and usage"; Tags="doc,architecture,sprint-5"; Iteration="Sprint 5"}
        )
    }

    $totalTasksCreated = 0
    $totalTasksFailed = 0

    foreach ($epicName in $tasksByEpic.Keys) {
        if (-not $script:createdEpics.ContainsKey($epicName)) {
            Write-Warning "Epic '$epicName' not found in created epics. Skipping tasks."
            continue
        }

        $epicId = $script:createdEpics[$epicName]
        $tasks = $tasksByEpic[$epicName]

        Write-Step "Creating tasks for Epic: $epicName (ID: $epicId)"

        foreach ($task in $tasks) {
            try {
                # Create the task
                $taskResult = Invoke-AzureDevOpsCommand `
                    -Command "az boards work-item create --title '$($task.Title)' --type 'Task' --description '$($task.Description)' --iteration '$($task.Iteration)' --fields 'System.Tags=$($task.Tags)' --output json" `
                    -SuccessMessage "  Created: $($task.Title)"

                if ($taskResult -and -not $WhatIf) {
                    $taskData = $taskResult | ConvertFrom-Json
                    $taskId = $taskData.id

                    # Link to parent epic
                    Invoke-AzureDevOpsCommand `
                        -Command "az boards work-item relation add --id $taskId --relation-type 'System.LinkTypes.Hierarchy-Reverse' --target-id $epicId --output json" `
                        -SuccessMessage "  Linked to Epic $epicId" `
                        -IgnoreError

                    $totalTasksCreated++

                    # Brief pause to avoid API throttling
                    Start-Sleep -Milliseconds 300
                }
            } catch {
                Write-Error "  Failed to create task: $($task.Title)"
                $totalTasksFailed++
            }
        }

        Write-Host ""
    }

    Write-Host ""
    Write-Success "Task Creation Summary:"
    Write-Success "  Tasks Created: $totalTasksCreated"
    if ($totalTasksFailed -gt 0) {
        Write-Warning "  Tasks Failed: $totalTasksFailed"
    }
} else {
    Write-Header "Step 7: Skipping Task Creation"
}

# ============================================================================
# Summary and Next Steps
# ============================================================================

Write-Header "Setup Complete!"

Write-ColorOutput "`nProject Summary:" $ColorInfo
Write-Success "Organization: $Organization"
Write-Success "Project: $ProjectName"
Write-Success "Project URL: $Organization/$ProjectName"

Write-ColorOutput "`nNext Steps:" $ColorInfo
Write-ColorOutput "1. Navigate to: $Organization/$ProjectName/_boards" "White"
Write-ColorOutput "2. Review the created epics and tasks" "White"
Write-ColorOutput "3. Configure board columns (Backlog, To Do, In Progress, Code Review, Testing, Done)" "White"
Write-ColorOutput "4. Assign tasks to team members" "White"
Write-ColorOutput "5. Set up CI/CD pipeline using the cicd-pipeline.md guide" "White"
Write-ColorOutput "6. Begin Sprint 0 with foundation tasks" "White"

Write-ColorOutput "`nQuick Links:" $ColorInfo
Write-ColorOutput "  Boards:    $Organization/$ProjectName/_boards/board" "Cyan"
Write-ColorOutput "  Backlogs:  $Organization/$ProjectName/_backlogs/backlog" "Cyan"
Write-ColorOutput "  Sprints:   $Organization/$ProjectName/_sprints" "Cyan"
Write-ColorOutput "  Repos:     $Organization/$ProjectName/_git" "Cyan"
Write-ColorOutput "  Pipelines: $Organization/$ProjectName/_build" "Cyan"

Write-Host ""
Write-ColorOutput "============================================================================" $ColorHeader
Write-ColorOutput "Script execution completed successfully!" $ColorSuccess
Write-ColorOutput "============================================================================" $ColorHeader
Write-Host ""
