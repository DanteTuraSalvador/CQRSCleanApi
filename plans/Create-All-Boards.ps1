# PowerShell Script to Create All Boards for CQRS API Improvements
# This script creates all work items for the 9 epics with proper hierarchy

param(
    [string]$Organization = "https://dev.azure.com/tengtium-io",
    [string]$ProjectName = "CQRSCleanApi-Improvements"
)

Write-Host "================================" -ForegroundColor Magenta
Write-Host "Creating All Boards for CQRS API" -ForegroundColor Magenta
Write-Host "================================" -ForegroundColor Magenta
Write-Host ""

# Configure defaults
Write-Host "Configuring Azure DevOps..." -ForegroundColor Cyan
az devops configure --defaults organization=$Organization project=$ProjectName

# Epic IDs (already created)
$epicIds = @{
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

# Tasks for each epic
$tasksByEpic = @{
    "Code Quality & Maintainability" = @(
        @{Title="[FEATURE] Code Organization & Structure"; Description="Improve the overall code organization and structure following clean architecture principles"; Tags="feature,architecture,sprint-1"},
        @{Title="[FEATURE] Technical Debt Reduction"; Description="Identify and reduce technical debt in the codebase"; Tags="feature,development,sprint-1"},
        @{Title="[FEATURE] Code Standards Implementation"; Description="Implement consistent coding standards across the project"; Tags="feature,development,sprint-1"},
        @{Title="[STORY] Refactor Command Handlers"; Description="Refactor command handlers to follow best practices"; Tags="user-story,development,sprint-1"},
        @{Title="[STORY] Refactor Query Handlers"; Description="Refactor query handlers to follow best practices"; Tags="user-story,development,sprint-1"},
        @{Title="[STORY] Implement Repository Pattern"; Description="Implement repository pattern for data access"; Tags="user-story,development,sprint-1"},
        @{Title="[STORY] Add Unit Tests for Business Logic"; Description="Add comprehensive unit tests for business logic"; Tags="user-story,qa,sprint-1"},
        @{Title="[TECH] Configure Code Analysis Tools"; Description="Configure code analysis tools for quality checks"; Tags="tech,devops,sprint-0"},
        @{Title="[TECH] Set Up Code Coverage Reporting"; Description="Set up code coverage reporting for the project"; Tags="tech,devops,sprint-0"},
        @{Title="[DOC] Document Coding Standards"; Description="Create documentation for coding standards"; Tags="doc,architecture,sprint-5"}
    )
    "Security Implementation" = @(
        @{Title="[FEATURE] Authentication & Authorization"; Description="Implement comprehensive authentication and authorization"; Tags="feature,security,sprint-1"},
        @{Title="[FEATURE] Input Validation & Sanitization"; Description="Implement input validation and sanitization"; Tags="feature,security,sprint-1"},
        @{Title="[FEATURE] API Security Headers"; Description="Add security headers to API responses"; Tags="feature,security,sprint-1"},
        @{Title="[STORY] Implement JWT Authentication"; Description="Implement JWT-based authentication"; Tags="user-story,development,sprint-1"},
        @{Title="[STORY] Add Role-Based Access Control"; Description="Add role-based access control to the API"; Tags="user-story,development,sprint-1"},
        @{Title="[STORY] Secure API Endpoints"; Description="Secure all API endpoints with proper authorization"; Tags="user-story,development,sprint-1"},
        @{Title="[STORY] Implement Rate Limiting"; Description="Implement rate limiting to prevent abuse"; Tags="user-story,development,sprint-1"},
        @{Title="[TECH] Configure Security Headers"; Description="Configure security headers in the application"; Tags="tech,devops,sprint-1"},
        @{Title="[TECH] Set Up Security Scanning"; Description="Set up automated security scanning"; Tags="tech,devops,sprint-0"},
        @{Title="[DOC] Document Security Architecture"; Description="Document the security architecture"; Tags="doc,architecture,sprint-5"}
    )
    "Monitoring & Observability" = @(
        @{Title="[FEATURE] Application Logging"; Description="Implement comprehensive application logging"; Tags="feature,devops,sprint-2"},
        @{Title="[FEATURE] Performance Monitoring"; Description="Implement performance monitoring for the API"; Tags="feature,devops,sprint-2"},
        @{Title="[FEATURE] Health Checks"; Description="Implement health checks for the application"; Tags="feature,devops,sprint-2"},
        @{Title="[STORY] Implement Structured Logging"; Description="Implement structured logging with correlation IDs"; Tags="user-story,development,sprint-2"},
        @{Title="[STORY] Add Performance Metrics"; Description="Add performance metrics collection"; Tags="user-story,development,sprint-2"},
        @{Title="[STORY] Create Health Check Endpoints"; Description="Create health check endpoints for monitoring"; Tags="user-story,development,sprint-2"},
        @{Title="[STORY] Set Up Alerting"; Description="Set up alerting for critical issues"; Tags="user-story,devops,sprint-2"},
        @{Title="[TECH] Configure Log Aggregation"; Description="Configure log aggregation and analysis"; Tags="tech,devops,sprint-2"},
        @{Title="[TECH] Set Up Monitoring Dashboard"; Description="Set up monitoring dashboard"; Tags="tech,devops,sprint-2"},
        @{Title="[DOC] Document Monitoring Procedures"; Description="Document monitoring procedures"; Tags="doc,devops,sprint-5"}
    )
    "Performance Optimization" = @(
        @{Title="[FEATURE] Caching Implementation"; Description="Implement caching strategy for the API"; Tags="feature,development,sprint-3"},
        @{Title="[FEATURE] Database Optimization"; Description="Optimize database queries and connections"; Tags="feature,development,sprint-3"},
        @{Title="[FEATURE] Response Time Improvement"; Description="Improve API response times"; Tags="feature,development,sprint-3"},
        @{Title="[STORY] Implement Redis Caching"; Description="Implement Redis caching for frequently accessed data"; Tags="user-story,development,sprint-3"},
        @{Title="[STORY] Optimize Database Queries"; Description="Optimize slow database queries"; Tags="user-story,development,sprint-3"},
        @{Title="[STORY] Add Response Compression"; Description="Add response compression to reduce payload size"; Tags="user-story,development,sprint-3"},
        @{Title="[STORY] Implement Async Processing"; Description="Implement async processing for long-running operations"; Tags="user-story,development,sprint-3"},
        @{Title="[TECH] Configure Caching Strategy"; Description="Configure caching strategy and policies"; Tags="tech,devops,sprint-3"},
        @{Title="[TECH] Set Up Performance Testing"; Description="Set up automated performance testing"; Tags="tech,qa,sprint-3"},
        @{Title="[DOC] Document Performance Guidelines"; Description="Document performance guidelines"; Tags="doc,architecture,sprint-5"}
    )
    "API Design & Usability" = @(
        @{Title="[FEATURE] API Versioning"; Description="Implement API versioning strategy"; Tags="feature,architecture,sprint-4"},
        @{Title="[FEATURE] HATEOAS Implementation"; Description="Implement HATEOAS for API responses"; Tags="feature,development,sprint-4"},
        @{Title="[FEATURE] Error Response Standardization"; Description="Standardize error responses across the API"; Tags="feature,development,sprint-4"},
        @{Title="[STORY] Implement API Versioning"; Description="Implement versioning for all API endpoints"; Tags="user-story,development,sprint-4"},
        @{Title="[STORY] Add HATEOAS Links"; Description="Add HATEOAS links to API responses"; Tags="user-story,development,sprint-4"},
        @{Title="[STORY] Standardize Error Responses"; Description="Standardize error response format"; Tags="user-story,development,sprint-4"},
        @{Title="[STORY] Create API Documentation"; Description="Create comprehensive API documentation"; Tags="user-story,doc,sprint-4"},
        @{Title="[TECH] Set Up API Testing"; Description="Set up automated API testing"; Tags="tech,qa,sprint-4"},
        @{Title="[TECH] Configure API Gateway"; Description="Configure API gateway for routing"; Tags="tech,devops,sprint-4"},
        @{Title="[DOC] Document API Design Principles"; Description="Document API design principles"; Tags="doc,architecture,sprint-5"}
    )
    "Testing & Quality Assurance" = @(
        @{Title="[FEATURE] Unit Testing Framework"; Description="Implement comprehensive unit testing framework"; Tags="feature,qa,sprint-5"},
        @{Title="[FEATURE] Integration Testing"; Description="Implement integration testing framework"; Tags="feature,qa,sprint-5"},
        @{Title="[FEATURE] End-to-End Testing"; Description="Implement end-to-end testing framework"; Tags="feature,qa,sprint-5"},
        @{Title="[STORY] Add Unit Tests for Commands"; Description="Add unit tests for all command handlers"; Tags="user-story,qa,sprint-5"},
        @{Title="[STORY] Add Unit Tests for Queries"; Description="Add unit tests for all query handlers"; Tags="user-story,qa,sprint-5"},
        @{Title="[STORY] Implement Integration Tests"; Description="Implement integration tests for API endpoints"; Tags="user-story,qa,sprint-5"},
        @{Title="[STORY] Create E2E Test Scenarios"; Description="Create end-to-end test scenarios"; Tags="user-story,qa,sprint-5"},
        @{Title="[TECH] Configure Test Automation"; Description="Configure automated test execution"; Tags="tech,devops,sprint-5"},
        @{Title="[TECH] Set Up Test Reporting"; Description="Set up test reporting and metrics"; Tags="tech,devops,sprint-5"},
        @{Title="[DOC] Document Testing Strategy"; Description="Document the testing strategy"; Tags="doc,qa,sprint-5"}
    )
    "CI/CD & DevOps" = @(
        @{Title="[FEATURE] Build Pipeline"; Description="Create comprehensive build pipeline"; Tags="feature,devops,sprint-0"},
        @{Title="[FEATURE] Release Pipeline"; Description="Create automated release pipeline"; Tags="feature,devops,sprint-0"},
        @{Title="[FEATURE] Infrastructure as Code"; Description="Implement infrastructure as code"; Tags="feature,devops,sprint-0"},
        @{Title="[STORY] Create Build Pipeline"; Description="Create build pipeline with automated testing"; Tags="user-story,devops,sprint-0"},
        @{Title="[STORY] Create Release Pipeline"; Description="Create release pipeline with environments"; Tags="user-story,devops,sprint-0"},
        @{Title="[STORY] Implement IaC"; Description="Implement infrastructure as code using ARM templates"; Tags="user-story,devops,sprint-0"},
        @{Title="[STORY] Set Up Automated Deployment"; Description="Set up automated deployment to staging and production"; Tags="user-story,devops,sprint-0"},
        @{Title="[TECH] Configure CI/CD Pipeline"; Description="Configure complete CI/CD pipeline"; Tags="tech,devops,sprint-0"},
        @{Title="[TECH] Set Up Monitoring"; Description="Set up monitoring for CI/CD pipeline"; Tags="tech,devops,sprint-0"},
        @{Title="[DOC] Document Deployment Process"; Description="Document the deployment process"; Tags="doc,devops,sprint-5"}
    )
    "Documentation & Knowledge Sharing" = @(
        @{Title="[FEATURE] Technical Documentation"; Description="Create comprehensive technical documentation"; Tags="feature,doc,sprint-5"},
        @{Title="[FEATURE] API Documentation"; Description="Create detailed API documentation"; Tags="feature,doc,sprint-5"},
        @{Title="[FEATURE] Architecture Documentation"; Description="Create architecture documentation"; Tags="feature,doc,sprint-5"},
        @{Title="[STORY] Create Technical Guides"; Description="Create technical guides for developers"; Tags="user-story,doc,sprint-5"},
        @{Title="[STORY] Document API Endpoints"; Description="Document all API endpoints with examples"; Tags="user-story,doc,sprint-5"},
        @{Title="[STORY] Create Architecture Diagrams"; Description="Create architecture diagrams and documentation"; Tags="user-story,doc,sprint-5"},
        @{Title="[STORY] Set Up Knowledge Base"; Description="Set up knowledge base for the team"; Tags="user-story,doc,sprint-5"},
        @{Title="[TECH] Configure Documentation Site"; Description="Configure documentation site with search"; Tags="tech,devops,sprint-5"},
        @{Title="[TECH] Set Up Wiki"; Description="Set up project wiki for collaboration"; Tags="tech,devops,sprint-5"},
        @{Title="[DOC] Create Documentation Standards"; Description="Create documentation standards and templates"; Tags="doc,architecture,sprint-5"}
    )
    "Advanced Features" = @(
        @{Title="[FEATURE] Event Sourcing"; Description="Implement event sourcing pattern"; Tags="feature,architecture,sprint-5"},
        @{Title="[FEATURE] Background Jobs"; Description="Implement background job processing"; Tags="feature,development,sprint-5"},
        @{Title="[FEATURE] Feature Flags"; Description="Implement feature flag system"; Tags="feature,development,sprint-5"},
        @{Title="[STORY] Implement Event Sourcing"; Description="Implement event sourcing for aggregate roots"; Tags="user-story,development,sprint-5"},
        @{Title="[STORY] Add Background Job Processing"; Description="Add background job processing using Hangfire"; Tags="user-story,development,sprint-5"},
        @{Title="[STORY] Implement Feature Flags"; Description="Implement feature flags using LaunchDarkly"; Tags="user-story,development,sprint-5"},
        @{Title="[STORY] Create Event Store"; Description="Create event store for event sourcing"; Tags="user-story,development,sprint-5"},
        @{Title="[TECH] Configure Event Bus"; Description="Configure event bus for event-driven architecture"; Tags="tech,devops,sprint-5"},
        @{Title="[TECH] Set Up Job Queue"; Description="Set up job queue for background processing"; Tags="tech,devops,sprint-5"},
        @{Title="[DOC] Document Advanced Features"; Description="Document advanced features and their usage"; Tags="doc,architecture,sprint-5"}
    )
}

# Function to create a task and link it to an epic
function Create-TaskAndLink {
    param(
        [string]$Title,
        [string]$Description,
        [string]$Tags,
        [int]$EpicId
    )
    
    # Create the task
    $task = az boards work-item create `
        --title $Title `
        --type "Task" `
        --description $Description `
        --area $ProjectName `
        --fields "System.Tags=$Tags" `
        --output json
    
    $taskId = ($task | ConvertFrom-Json).id
    
    # Link the task to the epic (using Child relation)
    az boards work-item relation add `
        --id $taskId `
        --relation-type "System.LinkTypes.Hierarchy-Forward" `
        --target-id $EpicId | Out-Null
    
    Write-Host "  Created task '$Title' (ID: $taskId) and linked to Epic $EpicId"
    return $taskId
}

# Main execution
Write-Host "Creating all tasks for CQRS API Improvements project..."
Write-Host "Organization: $Organization"
Write-Host "Project: $ProjectName"
Write-Host ""

$totalTasksCreated = 0

foreach ($epicName in $tasksByEpic.Keys) {
    $epicId = $epicIds[$epicName]
    $tasks = $tasksByEpic[$epicName]
    
    Write-Host "Creating tasks for Epic: $epicName (ID: $epicId)" -ForegroundColor Yellow
    Write-Host "----------------------------------------"
    
    foreach ($task in $tasks) {
        $taskId = Create-TaskAndLink -Title $task.Title -Description $task.Description -Tags $task.Tags -EpicId $epicId
        $totalTasksCreated++
        Start-Sleep -Milliseconds 500  # Brief pause to avoid API throttling
    }
    
    Write-Host ""
}

Write-Host "========================================" -ForegroundColor Green
Write-Host "Task creation complete!" -ForegroundColor Green
Write-Host "Total tasks created: $totalTasksCreated" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green

# Instructions for next steps
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "1. Navigate to the Azure DevOps project: $Organization/$ProjectName" -ForegroundColor White
Write-Host "2. Review the created tasks and their links to epics" -ForegroundColor White
Write-Host "3. Assign tasks to team members" -ForegroundColor White
Write-Host "4. Configure board columns: Backlog, To Do, In Progress, Code Review, Testing, Done" -ForegroundColor White
Write-Host "5. Begin Sprint 0 with foundation tasks" -ForegroundColor White
Write-Host ""