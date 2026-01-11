# PowerShell Script to Create Agile Boards for CQRS API Improvements
# This script creates the proper Agile hierarchy: Epic → Feature → User Story → Task

param(
    [string]$Organization = "https://dev.azure.com/tengtium-io",
    [string]$ProjectName = "CQRSCleanApi-Improvements"
)

Write-Host "================================" -ForegroundColor Magenta
Write-Host "Creating Agile Boards for CQRS API" -ForegroundColor Magenta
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

# Features for each epic
$featuresByEpic = @{
    "Code Quality & Maintainability" = @(
        @{Title="Code Organization & Structure"; Description="Improve the overall code organization and structure following clean architecture principles"},
        @{Title="Technical Debt Reduction"; Description="Identify and reduce technical debt in the codebase"},
        @{Title="Code Standards Implementation"; Description="Implement consistent coding standards across the project"}
    )
    "Security Implementation" = @(
        @{Title="Authentication & Authorization"; Description="Implement comprehensive authentication and authorization"},
        @{Title="Input Validation & Sanitization"; Description="Implement input validation and sanitization"},
        @{Title="API Security Headers"; Description="Add security headers to API responses"}
    )
    "Monitoring & Observability" = @(
        @{Title="Application Logging"; Description="Implement comprehensive application logging"},
        @{Title="Performance Monitoring"; Description="Implement performance monitoring for the API"},
        @{Title="Health Checks"; Description="Implement health checks for the application"}
    )
    "Performance Optimization" = @(
        @{Title="Caching Implementation"; Description="Implement caching strategy for the API"},
        @{Title="Database Optimization"; Description="Optimize database queries and connections"},
        @{Title="Response Time Improvement"; Description="Improve API response times"}
    )
    "API Design & Usability" = @(
        @{Title="API Versioning"; Description="Implement API versioning strategy"},
        @{Title="HATEOAS Implementation"; Description="Implement HATEOAS for API responses"},
        @{Title="Error Response Standardization"; Description="Standardize error responses across the API"}
    )
    "Testing & Quality Assurance" = @(
        @{Title="Unit Testing Framework"; Description="Implement comprehensive unit testing framework"},
        @{Title="Integration Testing"; Description="Implement integration testing framework"},
        @{Title="End-to-End Testing"; Description="Implement end-to-end testing framework"}
    )
    "CI/CD & DevOps" = @(
        @{Title="Build Pipeline"; Description="Create comprehensive build pipeline"},
        @{Title="Release Pipeline"; Description="Create automated release pipeline"},
        @{Title="Infrastructure as Code"; Description="Implement infrastructure as code"}
    )
    "Documentation & Knowledge Sharing" = @(
        @{Title="Technical Documentation"; Description="Create comprehensive technical documentation"},
        @{Title="API Documentation"; Description="Create detailed API documentation"},
        @{Title="Architecture Documentation"; Description="Create architecture documentation"}
    )
    "Advanced Features" = @(
        @{Title="Event Sourcing"; Description="Implement event sourcing pattern"},
        @{Title="Background Jobs"; Description="Implement background job processing"},
        @{Title="Feature Flags"; Description="Implement feature flag system"}
    )
}

# User Stories for each feature
$userStoriesByFeature = @{
    "Code Organization & Structure" = @(
        @{Title="Refactor Command Handlers"; Description="As a developer, I want command handlers to follow best practices so that the code is maintainable"},
        @{Title="Refactor Query Handlers"; Description="As a developer, I want query handlers to follow best practices so that the code is maintainable"},
        @{Title="Implement Repository Pattern"; Description="As a developer, I want repository pattern implemented so that data access is consistent"}
    )
    "Technical Debt Reduction" = @(
        @{Title="Update Dependencies"; Description="As a developer, I want to update all dependencies so that we have the latest security patches"},
        @{Title="Remove Unused Code"; Description="As a developer, I want to remove unused code so that the codebase is clean"},
        @{Title="Optimize Performance Bottlenecks"; Description="As a user, I want performance bottlenecks optimized so that the application is faster"}
    )
    "Code Standards Implementation" = @(
        @{Title="Implement Coding Standards"; Description="As a developer, I want consistent coding standards so that the code is readable"},
        @{Title="Add Code Analysis Tools"; Description="As a developer, I want code analysis tools so that quality is maintained"},
        @{Title="Set Up Code Coverage"; Description="As a developer, I want code coverage reporting so that we can track test quality"}
    )
    "Authentication & Authorization" = @(
        @{Title="Implement JWT Authentication"; Description="As a user, I want JWT authentication so that I can securely access the API"},
        @{Title="Add Role-Based Access Control"; Description="As an admin, I want role-based access control so that users have appropriate permissions"},
        @{Title="Secure API Endpoints"; Description="As a user, I want all API endpoints secured so that data is protected"}
    )
    "Input Validation & Sanitization" = @(
        @{Title="Validate Input Data"; Description="As a developer, I want input validation so that invalid data is rejected"},
        @{Title="Sanitize User Input"; Description="As a developer, I want input sanitization so that injection attacks are prevented"},
        @{Title="Implement Rate Limiting"; Description="As a user, I want rate limiting so that the API is protected from abuse"}
    )
    "API Security Headers" = @(
        @{Title="Add Security Headers"; Description="As a security officer, I want security headers so that the API is protected from common vulnerabilities"},
        @{Title="Configure CORS Policy"; Description="As a developer, I want CORS policy configured so that only authorized domains can access the API"},
        @{Title="Set Up Security Scanning"; Description="As a security officer, I want security scanning so that vulnerabilities are detected early"}
    )
    "Application Logging" = @(
        @{Title="Implement Structured Logging"; Description="As a developer, I want structured logging so that logs are searchable and analyzable"},
        @{Title="Add Correlation IDs"; Description="As a developer, I want correlation IDs so that I can trace requests across services"},
        @{Title="Configure Log Levels"; Description="As an operator, I want configurable log levels so that I can control verbosity"}
    )
    "Performance Monitoring" = @(
        @{Title="Add Performance Metrics"; Description="As an operator, I want performance metrics so that I can monitor system health"},
        @{Title="Create Performance Dashboard"; Description="As an operator, I want a performance dashboard so that I can visualize metrics"},
        @{Title="Set Up Alerting"; Description="As an operator, I want alerting so that I'm notified of performance issues"}
    )
    "Health Checks" = @(
        @{Title="Create Health Check Endpoints"; Description="As an operator, I want health check endpoints so that I can monitor system status"},
        @{Title="Monitor Database Connectivity"; Description="As an operator, I want database connectivity monitoring so that I know if the database is accessible"},
        @{Title="Check External Dependencies"; Description="As an operator, I want external dependency checks so that I know if external services are available"}
    )
    "Caching Implementation" = @(
        @{Title="Implement Redis Caching"; Description="As a user, I want frequently accessed data cached so that response times are faster"},
        @{Title="Configure Cache Invalidation"; Description="As a developer, I want cache invalidation so that stale data is not served"},
        @{Title="Add Cache Monitoring"; Description="As an operator, I want cache monitoring so that I can track cache performance"}
    )
    "Database Optimization" = @(
        @{Title="Optimize Slow Queries"; Description="As a user, I want slow queries optimized so that response times are faster"},
        @{Title="Add Database Indexing"; Description="As a developer, I want proper database indexing so that queries are efficient"},
        @{Title="Implement Connection Pooling"; Description="As an operator, I want connection pooling so that database resources are used efficiently"}
    )
    "Response Time Improvement" = @(
        @{Title="Add Response Compression"; Description="As a user, I want response compression so that payload sizes are smaller"},
        @{Title="Implement Async Processing"; Description="As a user, I want async processing so that long-running operations don't block responses"},
        @{Title="Optimize Serialization"; Description="As a developer, I want optimized serialization so that data processing is faster"}
    )
    "API Versioning" = @(
        @{Title="Implement API Versioning"; Description="As a developer, I want API versioning so that I can make breaking changes without affecting existing clients"},
        @{Title="Version All Endpoints"; Description="As a developer, I want all endpoints versioned so that API evolution is clear"},
        @{Title="Document Version Changes"; Description="As a developer, I want version changes documented so that clients know what to expect"}
    )
    "HATEOAS Implementation" = @(
        @{Title="Add HATEOAS Links"; Description="As a developer, I want HATEOAS links so that API is discoverable"},
        @{Title="Implement Link Relations"; Description="As a developer, I want proper link relations so that API navigation is intuitive"},
        @{Title="Document Link Usage"; Description="As a developer, I want link usage documented so that clients understand how to use them"}
    )
    "Error Response Standardization" = @(
        @{Title="Standardize Error Format"; Description="As a developer, I want standardized error format so that error handling is consistent"},
        @{Title="Add Error Codes"; Description="As a developer, I want error codes so that errors are machine-readable"},
        @{Title="Document Error Responses"; Description="As a developer, I want error responses documented so that clients know how to handle errors"}
    )
    "Unit Testing Framework" = @(
        @{Title="Add Unit Tests for Commands"; Description="As a developer, I want unit tests for commands so that business logic is verified"},
        @{Title="Add Unit Tests for Queries"; Description="As a developer, I want unit tests for queries so that data retrieval is verified"},
        @{Title="Set Up Test Automation"; Description="As a developer, I want test automation so that tests run automatically"}
    )
    "Integration Testing" = @(
        @{Title="Implement Integration Tests"; Description="As a developer, I want integration tests so that component interactions are verified"},
        @{Title="Test API Endpoints"; Description="As a developer, I want API endpoint tests so that external interfaces work correctly"},
        @{Title="Set Up Test Data Management"; Description="As a developer, I want test data management so that tests are consistent"}
    )
    "End-to-End Testing" = @(
        @{Title="Create E2E Test Scenarios"; Description="As a QA engineer, I want E2E test scenarios so that complete workflows are tested"},
        @{Title="Automate E2E Tests"; Description="As a QA engineer, I want automated E2E tests so that testing is efficient"},
        @{Title="Set Up Test Reporting"; Description="As a QA engineer, I want test reporting so that test results are visible"}
    )
    "Build Pipeline" = @(
        @{Title="Create Build Pipeline"; Description="As a developer, I want a build pipeline so that code is built automatically"},
        @{Title="Add Automated Testing"; Description="As a developer, I want automated testing in builds so that quality is ensured"},
        @{Title="Configure Build Triggers"; Description="As a developer, I want build triggers so that builds run on code changes"}
    )
    "Release Pipeline" = @(
        @{Title="Create Release Pipeline"; Description="As a DevOps engineer, I want a release pipeline so that deployments are automated"},
        @{Title="Set Up Environments"; Description="As a DevOps engineer, I want multiple environments so that deployments can be staged"},
        @{Title="Configure Deployment Gates"; Description="As a DevOps engineer, I want deployment gates so that releases are controlled"}
    )
    "Infrastructure as Code" = @(
        @{Title="Implement IaC"; Description="As a DevOps engineer, I want infrastructure as code so that environments are reproducible"},
        @{Title="Create ARM Templates"; Description="As a DevOps engineer, I want ARM templates so that Azure resources are defined in code"},
        @{Title="Version Infrastructure"; Description="As a DevOps engineer, I want infrastructure versioning so that changes are tracked"}
    )
    "Technical Documentation" = @(
        @{Title="Create Technical Guides"; Description="As a developer, I want technical guides so that development practices are documented"},
        @{Title="Document Architecture"; Description="As an architect, I want architecture documentation so that system design is clear"},
        @{Title="Create Development Standards"; Description="As a developer, I want development standards so that code quality is consistent"}
    )
    "API Documentation" = @(
        @{Title="Document API Endpoints"; Description="As a developer, I want API endpoints documented so that usage is clear"},
        @{Title="Add API Examples"; Description="As a developer, I want API examples so that implementation is easier"},
        @{Title="Create OpenAPI Specification"; Description="As a developer, I want OpenAPI specification so that API is machine-readable"}
    )
    "Architecture Documentation" = @(
        @{Title="Create Architecture Diagrams"; Description="As an architect, I want architecture diagrams so that system structure is visualized"},
        @{Title="Document Design Decisions"; Description="As an architect, I want design decisions documented so that rationale is clear"},
        @{Title="Create System Overview"; Description="As a stakeholder, I want system overview so that I understand the architecture"}
    )
    "Event Sourcing" = @(
        @{Title="Implement Event Sourcing"; Description="As a developer, I want event sourcing so that all changes are tracked"},
        @{Title="Create Event Store"; Description="As a developer, I want an event store so that events are persisted"},
        @{Title="Configure Event Bus"; Description="As a developer, I want an event bus so that events are distributed"}
    )
    "Background Jobs" = @(
        @{Title="Add Background Job Processing"; Description="As a developer, I want background job processing so that long-running tasks don't block responses"},
        @{Title="Set Up Job Queue"; Description="As a developer, I want a job queue so that jobs are processed efficiently"},
        @{Title="Implement Job Monitoring"; Description="As an operator, I want job monitoring so that I can track job status"}
    )
    "Feature Flags" = @(
        @{Title="Implement Feature Flags"; Description="As a developer, I want feature flags so that I can enable/disable features without deployment"},
        @{Title="Configure Flag Management"; Description="As a product owner, I want flag management so that I can control feature rollout"},
        @{Title="Add Flag Monitoring"; Description="As a developer, I want flag monitoring so that I can track feature usage"}
    )
}

# Tasks for each user story
$tasksByUserStory = @{
    "Refactor Command Handlers" = @(
        @{Title="Review Command Handler Structure"; Description="Review current command handler implementation"},
        @{Title="Apply SOLID Principles"; Description="Apply SOLID principles to command handlers"},
        @{Title="Add Unit Tests"; Description="Add unit tests for refactored command handlers"}
    )
    "Refactor Query Handlers" = @(
        @{Title="Review Query Handler Structure"; Description="Review current query handler implementation"},
        @{Title="Optimize Query Performance"; Description="Optimize query performance"},
        @{Title="Add Unit Tests"; Description="Add unit tests for refactored query handlers"}
    )
    "Implement Repository Pattern" = @(
        @{Title="Create Repository Interfaces"; Description="Create repository interfaces"},
        @{Title="Implement Repository Classes"; Description="Implement repository classes"},
        @{Title="Register Repositories"; Description="Register repositories in DI container"}
    )
    "Update Dependencies" = @(
        @{Title="Audit Current Dependencies"; Description="Audit all current dependencies"},
        @{Title="Update to Latest Versions"; Description="Update to latest stable versions"},
        @{Title="Test Updated Dependencies"; Description="Test that updated dependencies work correctly"}
    )
    "Remove Unused Code" = @(
        @{Title="Identify Unused Code"; Description="Identify unused code using code analysis tools"},
        @{Title="Remove Unused Classes"; Description="Remove unused classes and methods"},
        @{Title="Update Tests"; Description="Update tests after removing unused code"}
    )
    "Optimize Performance Bottlenecks" = @(
        @{Title="Profile Application"; Description="Profile application to identify bottlenecks"},
        @{Title="Implement Optimizations"; Description="Implement performance optimizations"},
        @{Title="Measure Improvements"; Description="Measure performance improvements"}
    )
    "Implement Coding Standards" = @(
        @{Title="Define Coding Standards"; Description="Define coding standards for the project"},
        @{Title="Configure Style Rules"; Description="Configure style rules in IDE"},
        @{Title="Create Code Review Checklist"; Description="Create code review checklist"}
    )
    "Add Code Analysis Tools" = @(
        @{Title="Select Code Analysis Tools"; Description="Select appropriate code analysis tools"},
        @{Title="Configure Static Analysis"; Description="Configure static code analysis"},
        @{Title="Set Up Quality Gates"; Description="Set up quality gates in CI/CD"}
    )
    "Set Up Code Coverage" = @(
        @{Title="Configure Coverage Tools"; Description="Configure code coverage tools"},
        @{Title="Set Coverage Thresholds"; Description="Set minimum coverage thresholds"},
        @{Title="Integrate with CI/CD"; Description="Integrate coverage reporting with CI/CD"}
    )
    "Implement JWT Authentication" = @(
        @{Title="Install JWT Packages"; Description="Install JWT authentication packages"},
        @{Title="Configure JWT Settings"; Description="Configure JWT token settings"},
        @{Title="Add Authentication Middleware"; Description="Add authentication middleware to pipeline"}
    )
    "Add Role-Based Access Control" = @(
        @{Title="Define User Roles"; Description="Define user roles and permissions"},
        @{Title="Implement Role Checks"; Description="Implement role-based access checks"},
        @{Title="Add Role Management UI"; Description="Add UI for role management"}
    )
    "Secure API Endpoints" = @(
        @{Title="Identify Public Endpoints"; Description="Identify which endpoints should be public"},
        @{Title="Add Authorization Attributes"; Description="Add authorization attributes to controllers"},
        @{Title="Test Security Implementation"; Description="Test security implementation"}
    )
    "Validate Input Data" = @(
        @{Title="Define Validation Rules"; Description="Define input validation rules"},
        @{Title="Implement Validation Attributes"; Description="Implement validation attributes"},
        @{Title="Add Validation Middleware"; Description="Add validation middleware to pipeline"}
    )
    "Sanitize User Input" = @(
        @{Title="Identify Input Vectors"; Description="Identify potential input attack vectors"},
        @{Title="Implement Sanitization"; Description="Implement input sanitization"},
        @{Title="Test Sanitization"; Description="Test sanitization effectiveness"}
    )
    "Implement Rate Limiting" = @(
        @{Title="Select Rate Limiting Strategy"; Description="Select appropriate rate limiting strategy"},
        @{Title="Implement Rate Limiter"; Description="Implement rate limiting middleware"},
        @{Title="Configure Rate Limits"; Description="Configure rate limits per endpoint"}
    )
    "Add Security Headers" = @(
        @{Title="Identify Required Headers"; Description="Identify required security headers"},
        @{Title="Configure Headers"; Description="Configure security headers in middleware"},
        @{Title="Test Header Implementation"; Description="Test security header implementation"}
    )
    "Configure CORS Policy" = @(
        @{Title="Define Allowed Origins"; Description="Define allowed origins for CORS"},
        @{Title="Configure CORS Middleware"; Description="Configure CORS middleware"},
        @{Title="Test CORS Configuration"; Description="Test CORS configuration"}
    )
    "Set Up Security Scanning" = @(
        @{Title="Select Security Tools"; Description="Select security scanning tools"},
        @{Title="Configure Scanning Pipeline"; Description="Configure security scanning in CI/CD"},
        @{Title="Set Up Alerting"; Description="Set up alerting for security issues"}
    )
    "Implement Structured Logging" = @(
        @{Title="Select Logging Framework"; Description="Select structured logging framework"},
        @{Title="Configure Log Format"; Description="Configure structured log format"},
        @{Title="Update Logging Calls"; Description="Update all logging calls to use structured format"}
    )
    "Add Correlation IDs" = @(
        @{Title="Generate Correlation IDs"; Description="Generate correlation IDs for requests"},
        @{Title="Pass Through Services"; Description="Pass correlation IDs through all services"},
        @{Title="Log Correlation IDs"; Description="Include correlation IDs in all log entries"}
    )
    "Configure Log Levels" = @(
        @{Title="Define Log Levels"; Description="Define appropriate log levels"},
        @{Title="Make Log Levels Configurable"; Description="Make log levels configurable"},
        @{Title="Test Log Configuration"; Description="Test log level configuration"}
    )
    "Add Performance Metrics" = @(
        @{Title="Select Metrics Framework"; Description="Select performance metrics framework"},
        @{Title="Define Key Metrics"; Description="Define key performance metrics"},
        @{Title="Implement Metrics Collection"; Description="Implement metrics collection"}
    )
    "Create Performance Dashboard" = @(
        @{Title="Select Dashboard Tool"; Description="Select dashboard visualization tool"},
        @{Title="Design Dashboard Layout"; Description="Design dashboard layout"},
        @{Title="Implement Dashboard"; Description="Implement performance dashboard"}
    )
    "Set Up Alerting" = @(
        @{Title="Define Alert Conditions"; Description="Define conditions for alerts"},
        @{Title="Configure Alert Channels"; Description="Configure alert notification channels"},
        @{Title="Test Alert System"; Description="Test alert system"}
    )
    "Create Health Check Endpoints" = @(
        @{Title="Define Health Check Criteria"; Description="Define criteria for health checks"},
        @{Title="Implement Health Check API"; Description="Implement health check endpoints"},
        @{Title="Add Health Check UI"; Description="Add UI for health check status"}
    )
    "Monitor Database Connectivity" = @(
        @{Title="Create Database Health Check"; Description="Create database connectivity health check"},
        @{Title="Monitor Connection Pool"; Description="Monitor database connection pool"},
        @{Title="Alert on Connection Issues"; Description="Alert on database connection issues"}
    )
    "Check External Dependencies" = @(
        @{Title="Identify External Services"; Description="Identify external service dependencies"},
        @{Title="Create Dependency Health Checks"; Description="Create health checks for dependencies"},
        @{Title="Monitor Dependency Status"; Description="Monitor external dependency status"}
    )
    "Implement Redis Caching" = @(
        @{Title="Install Redis Client"; Description="Install Redis client library"},
        @{Title="Configure Redis Connection"; Description="Configure Redis connection settings"},
        @{Title="Implement Caching Layer"; Description="Implement caching abstraction layer"}
    )
    "Configure Cache Invalidation" = @(
        @{Title="Define Invalidation Strategy"; Description="Define cache invalidation strategy"},
        @{Title="Implement Cache Expiration"; Description="Implement cache expiration logic"},
        @{Title="Add Manual Invalidation"; Description="Add manual cache invalidation endpoints"}
    )
    "Add Cache Monitoring" = @(
        @{Title="Monitor Cache Hit Ratio"; Description="Monitor cache hit/miss ratio"},
        @{Title="Track Cache Performance"; Description="Track cache performance metrics"},
        @{Title="Alert on Cache Issues"; Description="Alert on cache performance issues"}
    )
    "Optimize Slow Queries" = @(
        @{Title="Identify Slow Queries"; Description="Identify slow database queries"},
        @{Title="Analyze Query Plans"; Description="Analyze query execution plans"},
        @{Title="Implement Query Optimizations"; Description="Implement query optimizations"}
    )
    "Add Database Indexing" = @(
        @{Title="Analyze Query Patterns"; Description="Analyze common query patterns"},
        @{Title="Create Required Indexes"; Description="Create database indexes"},
        @{Title="Monitor Index Performance"; Description="Monitor index performance"}
    )
    "Implement Connection Pooling" = @(
        @{Title="Configure Connection Pool"; Description="Configure database connection pool"},
        @{Title="Set Pool Limits"; Description="Set appropriate pool limits"},
        @{Title="Monitor Pool Usage"; Description="Monitor connection pool usage"}
    )
    "Add Response Compression" = @(
        @{Title="Select Compression Algorithm"; Description="Select appropriate compression algorithm"},
        @{Title="Configure Compression Middleware"; Description="Configure response compression"},
        @{Title="Test Compression Effectiveness"; Description="Test compression effectiveness"}
    )
    "Implement Async Processing" = @(
        @{Title="Identify Long Operations"; Description="Identify long-running operations"},
        @{Title="Implement Async Patterns"; Description="Implement async processing patterns"},
        @{Title="Add Progress Tracking"; Description="Add progress tracking for async operations"}
    )
    "Optimize Serialization" = @(
        @{Title="Analyze Serialization Performance"; Description="Analyze current serialization performance"},
        @{Title="Select Faster Serializer"; Description="Select faster serialization library"},
        @{Title="Implement Optimized Serialization"; Description="Implement optimized serialization"}
    )
    "Implement API Versioning" = @(
        @{Title="Select Versioning Strategy"; Description="Select API versioning strategy"},
        @{Title="Implement Version Detection"; Description="Implement API version detection"},
        @{Title="Version All Controllers"; Description="Apply versioning to all controllers"}
    )
    "Version All Endpoints" = @(
        @{Title="Review Current Endpoints"; Description="Review all current API endpoints"},
        @{Title="Apply Version Attributes"; Description="Apply version attributes to endpoints"},
        @{Title="Test Versioned Endpoints"; Description="Test all versioned endpoints"}
    )
    "Document Version Changes" = @(
        @{Title="Track Version History"; Description="Track API version history"},
        @{Title="Document Breaking Changes"; Description="Document breaking changes between versions"},
        @{Title="Create Migration Guide"; Description="Create migration guide for API users"}
    )
    "Add HATEOAS Links" = @(
        @{Title="Design Link Structure"; Description="Design HATEOAS link structure"},
        @{Title="Implement Link Generation"; Description="Implement automatic link generation"},
        @{Title="Add Links to Responses"; Description="Add links to all API responses"}
    )
    "Implement Link Relations" = @(
        @{Title="Define Link Relations"; Description="Define standard link relations"},
        @{Title="Implement Link Headers"; Description="Implement link headers in responses"},
        @{Title="Document Link Usage"; Description="Document how to use HATEOAS links"}
    )
    "Document Link Usage" = @(
        @{Title="Create Link Examples"; Description="Create examples of link usage"},
        @{Title="Document Link Types"; Description="Document different link types"},
        @{Title="Add Link Best Practices"; Description="Document HATEOAS best practices"}
    )
    "Standardize Error Format" = @(
        @{Title="Define Error Format"; Description="Define standard error response format"},
        @{Title="Create Error Model"; Description="Create error response model"},
        @{Title="Implement Error Middleware"; Description="Implement error handling middleware"}
    )
    "Add Error Codes" = @(
        @{Title="Define Error Codes"; Description="Define standard error codes"},
        @{Title="Map Exceptions to Codes"; Description="Map exceptions to error codes"},
        @{Title="Document Error Codes"; Description="Document all error codes"}
    )
    "Document Error Responses" = @(
        @{Title="Create Error Documentation"; Description="Create error response documentation"},
        @{Title="Add Error Examples"; Description="Add examples of error responses"},
        @{Title="Document Error Handling"; Description="Document how to handle errors"}
    )
    "Add Unit Tests for Commands" = @(
        @{Title="Identify Command Tests"; Description="Identify all command handlers needing tests"},
        @{Title="Write Command Tests"; Description="Write unit tests for commands"},
        @{Title="Verify Test Coverage"; Description="Verify test coverage for commands"}
    )
    "Add Unit Tests for Queries" = @(
        @{Title="Identify Query Tests"; Description="Identify all query handlers needing tests"},
        @{Title="Write Query Tests"; Description="Write unit tests for queries"},
        @{Title="Verify Test Coverage"; Description="Verify test coverage for queries"}
    )
    "Set Up Test Automation" = @(
        @{Title="Configure Test Runner"; Description="Configure automated test runner"},
        @{Title="Set Up Test Triggers"; Description="Set up test execution triggers"},
        @{Title="Configure Test Reporting"; Description="Configure test result reporting"}
    )
    "Implement Integration Tests" = @(
        @{Title="Define Test Scenarios"; Description="Define integration test scenarios"},
        @{Title="Set Up Test Environment"; Description="Set up integration test environment"},
        @{Title="Write Integration Tests"; Description="Write integration test code"}
    )
    "Test API Endpoints" = @(
        @{Title="Identify Test Endpoints"; Description="Identify endpoints needing integration tests"},
        @{Title="Write Endpoint Tests"; Description="Write API endpoint tests"},
        @{Title="Verify Endpoint Behavior"; Description="Verify endpoint behavior under various conditions"}
    )
    "Set Up Test Data Management" = @(
        @{Title="Design Test Data Strategy"; Description="Design test data management strategy"},
        @{Title="Implement Test Data Factory"; Description="Implement test data factory"},
        @{Title="Clean Up Test Data"; Description="Implement test data cleanup"}
    )
    "Create E2E Test Scenarios" = @(
        @{Title="Define User Workflows"; Description="Define end-to-end user workflows"},
        @{Title="Create Test Scenarios"; Description="Create E2E test scenarios"},
        @{Title="Prioritize Test Scenarios"; Description="Prioritize test scenarios by importance"}
    )
    "Automate E2E Tests" = @(
        @{Title="Select E2E Test Framework"; Description="Select appropriate E2E test framework"},
        @{Title="Write Automated Tests"; Description="Write automated E2E tests"},
        @{Title="Configure Test Execution"; Description="Configure automated test execution"}
    )
    "Set Up Test Reporting" = @(
        @{Title="Configure Test Report Format"; Description="Configure test report format"},
        @{Title="Integrate with CI/CD"; Description="Integrate test reporting with CI/CD"},
        @{Title="Create Test Dashboard"; Description="Create test results dashboard"}
    )
    "Create Build Pipeline" = @(
        @{Title="Define Build Steps"; Description="Define build pipeline steps"},
        @{Title="Configure Build Triggers"; Description="Configure build triggers"},
        @{Title="Set Up Build Artifacts"; Description="Set up build artifact storage"}
    )
    "Add Automated Testing" = @(
        @{Title="Integrate Unit Tests"; Description="Integrate unit tests in build"},
        @{Title="Add Integration Tests"; Description="Add integration tests to build"},
        @{Title="Configure Test Failures"; Description="Configure build to fail on test failures"}
    )
    "Configure Build Triggers" = @(
        @{Title="Set Up Branch Triggers"; Description="Set up branch-based build triggers"},
        @{Title="Configure Pull Request Builds"; Description="Configure PR build validation"},
        @{Title="Set Up Scheduled Builds"; Description="Set up scheduled build runs"}
    )
    "Create Release Pipeline" = @(
        @{Title="Define Release Stages"; Description="Define release pipeline stages"},
        @{Title="Configure Stage Transitions"; Description="Configure stage transitions"},
        @{Title="Set Up Release Approvals"; Description="Set up release approval process"}
    )
    "Set Up Environments" = @(
        @{Title="Create Dev Environment"; Description="Set up development environment"},
        @{Title="Create Staging Environment"; Description="Set up staging environment"},
        @{Title="Create Production Environment"; Description="Set up production environment"}
    )
    "Configure Deployment Gates" = @(
        @{Title="Define Gate Criteria"; Description="Define deployment gate criteria"},
        @{Title="Configure Quality Gates"; Description="Configure quality gates"},
        @{Title="Set Up Gate Notifications"; Description="Set up gate failure notifications"}
    )
    "Implement IaC" = @(
        @{Title="Select IaC Tool"; Description="Select infrastructure as code tool"},
        @{Title="Define Infrastructure"; Description="Define infrastructure in code"},
        @{Title="Version IaC Code"; Description="Version infrastructure code"}
    )
    "Create ARM Templates" = @(
        @{Title="Design Resource Structure"; Description="Design Azure resource structure"},
        @{Title="Write ARM Templates"; Description="Write ARM templates for resources"},
        @{Title="Validate Templates"; Description="Validate ARM templates"}
    )
    "Version Infrastructure" = @(
        @{Title="Set Up IaC Repository"; Description="Set up repository for IaC code"},
        @{Title="Implement Version Control"; Description="Implement version control for infrastructure"},
        @{Title="Track Infrastructure Changes"; Description="Track infrastructure changes over time"}
    )
    "Create Technical Guides" = @(
        @{Title="Identify Documentation Needs"; Description="Identify technical documentation needs"},
        @{Title="Write Development Guides"; Description="Write development guides"},
        @{Title="Create Code Examples"; Description="Create code examples for guides"}
    )
    "Document Architecture" = @(
        @{Title="Create Architecture Diagrams"; Description="Create system architecture diagrams"},
        @{Title="Document Design Decisions"; Description="Document architectural design decisions"},
        @{Title="Create Architecture Overview"; Description="Create architecture overview document"}
    )
    "Create Development Standards" = @(
        @{Title="Define Coding Standards"; Description="Define project coding standards"},
        @{Title="Create Style Guide"; Description="Create code style guide"},
        @{Title="Document Best Practices"; Description="Document development best practices"}
    )
    "Document API Endpoints" = @(
        @{Title="Catalog All Endpoints"; Description="Catalog all API endpoints"},
        @{Title="Document Request/Response"; Description="Document request and response formats"},
        @{Title="Add Usage Examples"; Description="Add usage examples for each endpoint"}
    )
    "Add API Examples" = @(
        @{Title="Create Request Examples"; Description="Create example requests"},
        @{Title="Document Response Examples"; Description="Document example responses"},
        @{Title="Add Error Examples"; Description="Add error response examples"}
    )
    "Create OpenAPI Specification" = @(
        @{Title="Generate OpenAPI Spec"; Description="Generate OpenAPI specification"},
        @{Title="Customize API Documentation"; Description="Customize generated documentation"},
        @{Title="Set Up API Explorer"; Description="Set up interactive API explorer"}
    )
    "Create Architecture Diagrams" = @(
        @{Title="Design System Diagrams"; Description="Design system architecture diagrams"},
        @{Title="Create Component Diagrams"; Description="Create component-level diagrams"},
        @{Title="Document Data Flow"; Description="Document data flow through system"}
    )
    "Document Design Decisions" = @(
        @{Title="Record Design Rationale"; Description="Record rationale for design decisions"},
        @{Title="Document Trade-offs"; Description="Document design trade-offs"},
        @{Title="Create Decision Log"; Description="Create architectural decision log"}
    )
    "Create System Overview" = @(
        @{Title="Write Executive Summary"; Description="Write executive summary of system"},
        @{Title="Create High-Level Overview"; Description="Create high-level system overview"},
        @{Title="Document Business Value"; Description="Document business value of architecture"}
    )
    "Implement Event Sourcing" = @(
        @{Title="Design Event Schema"; Description="Design event schema for events"},
        @{Title="Implement Event Store"; Description="Implement event store for persistence"},
        @{Title="Create Event Handlers"; Description="Create event handlers for processing"}
    )
    "Create Event Store" = @(
        @{Title="Select Event Store Technology"; Description="Select appropriate event store technology"},
        @{Title="Implement Event Persistence"; Description="Implement event persistence mechanism"},
        @{Title="Create Event Retrieval"; Description="Create event retrieval mechanisms"}
    )
    "Configure Event Bus" = @(
        @{Title="Select Event Bus"; Description="Select appropriate event bus technology"},
        @{Title="Configure Event Publishing"; Description="Configure event publishing mechanism"},
        @{Title="Set Up Event Subscriptions"; Description="Set up event subscriptions"}
    )
    "Add Background Job Processing" = @(
        @{Title="Select Job Framework"; Description="Select background job framework"},
        @{Title="Implement Job Queue"; Description="Implement job queue mechanism"},
        @{Title="Create Job Processing"; Description="Create job processing logic"}
    )
    "Set Up Job Queue" = @(
        @{Title="Configure Queue Storage"; Description="Configure job queue storage"},
        @{Title="Implement Queue Management"; Description="Implement queue management"},
        @{Title="Set Up Queue Monitoring"; Description="Set up queue monitoring"}
    )
    "Implement Job Monitoring" = @(
        @{Title="Track Job Status"; Description="Track job execution status"},
        @{Title="Monitor Job Performance"; Description="Monitor job performance metrics"},
        @{Title="Alert on Job Failures"; Description="Alert on job failures"}
    )
    "Implement Feature Flags" = @(
        @{Title="Select Feature Flag Service"; Description="Select feature flag management service"},
        @{Title="Implement Flag Integration"; Description="Integrate feature flag service"},
        @{Title="Create Flag Wrappers"; Description="Create feature flag wrapper methods"}
    )
    "Configure Flag Management" = @(
        @{Title="Set Up Flag Dashboard"; Description="Set up feature flag management dashboard"},
        @{Title="Define Flag Permissions"; Description="Define who can modify flags"},
        @{Title="Implement Flag Auditing"; Description="Implement flag change auditing"}
    )
    "Add Flag Monitoring" = @(
        @{Title="Track Flag Usage"; Description="Track feature flag usage metrics"},
        @{Title="Monitor Flag Performance"; Description="Monitor impact of flags on performance"},
        @{Title="Alert on Flag Issues"; Description="Alert on flag-related issues"}
    )
}

# Function to create a work item and link it to a parent
function Create-WorkItemAndLink {
    param(
        [string]$Title,
        [string]$Description,
        [string]$Type,
        [string]$ParentId,
        [string]$RelationType = "System.LinkTypes.Hierarchy-Forward"
    )
    
    # Create the work item
    $workItem = az boards work-item create `
        --title $Title `
        --type $Type `
        --description $Description `
        --area $ProjectName `
        --output json
    
    $workItemId = ($workItem | ConvertFrom-Json).id
    
    # Link to parent if parent ID is provided
    if ($ParentId) {
        az boards work-item relation add `
            --id $workItemId `
            --relation-type $RelationType `
            --target-id $ParentId | Out-Null
    }
    
    Write-Host "  Created $Type '$Title' (ID: $workItemId)" -ForegroundColor Green
    return $workItemId
}

# Main execution
Write-Host "Creating Agile hierarchy for CQRS API Improvements..."
Write-Host "Organization: $Organization"
Write-Host "Project: $ProjectName"
Write-Host ""

$totalFeatures = 0
$totalUserStories = 0
$totalTasks = 0

# Create Features under each Epic
foreach ($epicName in $featuresByEpic.Keys) {
    $epicId = $epicIds[$epicName]
    $features = $featuresByEpic[$epicName]
    
    Write-Host "Creating Features for Epic: $epicName (ID: $epicId)" -ForegroundColor Yellow
    Write-Host "----------------------------------------"
    
    $featureIds = @{}
    foreach ($feature in $features) {
        $featureId = Create-WorkItemAndLink -Title $feature.Title -Description $feature.Description -Type "Feature" -ParentId $epicId
        $featureIds[$feature.Title] = $featureId
        $totalFeatures++
        Start-Sleep -Milliseconds 500
    }
    
    # Create User Stories under each Feature
    foreach ($featureName in $featureIds.Keys) {
        $featureId = $featureIds[$featureName]
        
        if ($userStoriesByFeature.ContainsKey($featureName)) {
            $userStories = $userStoriesByFeature[$featureName]
            
            Write-Host "Creating User Stories for Feature: $featureName" -ForegroundColor Cyan
            
            $userStoryIds = @{}
            foreach ($userStory in $userStories) {
                $userStoryId = Create-WorkItemAndLink -Title $userStory.Title -Description $userStory.Description -Type "User Story" -ParentId $featureId
                $userStoryIds[$userStory.Title] = $userStoryId
                $totalUserStories++
                Start-Sleep -Milliseconds 500
            }
            
            # Create Tasks under each User Story
            foreach ($userStoryTitle in $userStoryIds.Keys) {
                $userStoryId = $userStoryIds[$userStoryTitle]
                
                if ($tasksByUserStory.ContainsKey($userStoryTitle)) {
                    $tasks = $tasksByUserStory[$userStoryTitle]
                    
                    Write-Host "Creating Tasks for User Story: $userStoryTitle" -ForegroundColor Gray
                    
                    foreach ($task in $tasks) {
                        $taskId = Create-WorkItemAndLink -Title $task.Title -Description $task.Description -Type "Task" -ParentId $userStoryId
                        $totalTasks++
                        Start-Sleep -Milliseconds 500
                    }
                }
            }
        }
    }
    
    Write-Host ""
}

Write-Host "========================================" -ForegroundColor Green
Write-Host "Agile Board Creation Complete!" -ForegroundColor Green
Write-Host "Total Features Created: $totalFeatures" -ForegroundColor Green
Write-Host "Total User Stories Created: $totalUserStories" -ForegroundColor Green
Write-Host "Total Tasks Created: $totalTasks" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green

# Instructions for next steps
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "1. Navigate to the Azure DevOps project: $Organization/$ProjectName" -ForegroundColor White
Write-Host "2. Review the created work items and their hierarchy" -ForegroundColor White
Write-Host "3. Assign work items to team members" -ForegroundColor White
Write-Host "4. Configure board columns: Backlog, To Do, In Progress, Code Review, Testing, Done" -ForegroundColor White
Write-Host "5. Begin Sprint 0 with foundation tasks" -ForegroundColor White
Write-Host ""