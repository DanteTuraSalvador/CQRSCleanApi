# Implementation and Testing Script for CQRS API Improvements
# This script helps implement the planned improvements, run tests, and manage GitHub integration

param(
    [string]$Phase = "Sprint0",
    [switch]$Test,
    [switch]$Commit,
    [switch]$UpdateBoard
)

Write-Host "================================" -ForegroundColor Magenta
Write-Host "CQRS API Implementation Script" -ForegroundColor Magenta
Write-Host "================================" -ForegroundColor Magenta
Write-Host "Phase: $Phase" -ForegroundColor Cyan
Write-Host ""

# Configuration
$ProjectPath = "c:/Users/Dante Salvador/source/repos/CQRSCleanApi"
$GitHubRepo = "https://github.com/yourusername/CQRSCleanApi.git"
$AzureDevOpsProject = "CQRSCleanApi-Improvements"

# Phase 0: Foundation Setup
if ($Phase -eq "Sprint0") {
    Write-Host "Setting up foundation..." -ForegroundColor Yellow
    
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
    
    # 2. Create Azure DevOps pipeline
    Write-Host "Creating Azure DevOps pipeline..." -ForegroundColor Cyan
    $pipelineContent = @"
# Azure Pipelines for CQRS API
trigger:
  branches:
    include:
    - main
    - develop
  paths:
    exclude:
    - docs/*
    - README.md

pr:
  branches:
    include:
    - develop
    - feature/*

variables:
  buildConfiguration: 'Release'
  dotnetCoreVersion: '6.0.x'

stages:
- stage: Build
  displayName: 'Build and Test'
  jobs:
  - job: Build
    displayName: 'Build'
    pool:
      vmImage: 'windows-latest'
    steps:
    - task: UseDotNet@2
      displayName: 'Use .NET 6 SDK'
      inputs:
        packageType: 'sdk'
        version: '$(dotnetCoreVersion)'
    
    - task: DotNetCoreCLI@2
      displayName: 'Restore NuGet packages'
      inputs:
        command: 'restore'
        projects: '**/*.csproj'
    
    - task: DotNetCoreCLI@2
      displayName: 'Build solution'
      inputs:
        command: 'build'
        projects: '**/*.csproj'
        arguments: '--configuration $(buildConfiguration)'
    
    - task: DotNetCoreCLI@2
      displayName: 'Run Unit Tests'
      inputs:
        command: 'test'
        projects: 'tests/**/*.csproj'
        arguments: '--configuration $(buildConfiguration) --logger trx --collect:"XPlat Code Coverage"'
    
    - task: PublishCodeCoverageResults@1
      displayName: 'Publish Code Coverage'
      inputs:
        codeCoverageTool: 'Cobertura'
        summaryFileLocation: '**/coverage.cobertura.xml'
    
    - task: DotNetCoreCLI@2
      displayName: 'Publish Artifacts'
      inputs:
        command: 'publish'
        projects: 'src/TestNest.Admin.API/TestNest.Admin.API.csproj'
        arguments: '--configuration $(buildConfiguration) --output $(Build.ArtifactStagingDirectory)'
        publishWebProjects: false
        zipAfterPublish: true
    
    - task: PublishBuildArtifacts@1
      displayName: 'Publish Build Artifacts'
      inputs:
        PathtoPublish: '$(Build.ArtifactStagingDirectory)'
        ArtifactName: 'drop'

- stage: DeployDev
  displayName: 'Deploy to Development'
  dependsOn: Build
  condition: and(succeeded(), eq(variables['Build.SourceBranch'], 'refs/heads/develop'))
  jobs:
  - deployment: DeployDev
    displayName: 'Deploy to Dev'
    environment: 'Development'
    strategy:
      runOnce:
        deploy:
          steps:
          - task: AzureWebApp@1
            displayName: 'Deploy to Azure Web App'
            inputs:
              azureSubscription: 'YourAzureSubscription'
              appType: 'webApp'
              appName: 'CQRSCleanApi-Dev'
              package: '$(Pipeline.Workspace)/drop/*.zip'
              runtimeStack: 'DOTNETCORE'
              startUpCommand: 'dotnet TestNest.Admin.API.dll'
"@
    
    $pipelineContent | Out-File -FilePath "$ProjectPath/azure-pipelines/ci-cd.yml" -Encoding UTF8
    
    # 3. Create GitHub workflow
    Write-Host "Creating GitHub workflow..." -ForegroundColor Cyan
    $workflowContent = @"
name: CI/CD Pipeline

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ develop ]

jobs:
  build-and-test:
    runs-on: windows-latest
    steps:
    - uses: actions/checkout@v3
    
    - name: Setup .NET
      uses: actions/setup-dotnet@v3
      with:
        dotnet-version: '6.0.x'
    
    - name: Restore dependencies
      run: dotnet restore
    
    - name: Build
      run: dotnet build --configuration Release --no-restore
    
    - name: Test
      run: dotnet test --configuration Release --no-build --logger trx --collect:"XPlat Code Coverage"
    
    - name: Upload coverage reports
      uses: codecov/codecov-action@v3
      with:
        file: '**/coverage.cobertura.xml'
"@
    
    $workflowContent | Out-File -FilePath "$ProjectPath/.github/workflows/ci-cd.yml" -Encoding UTF8
    
    Write-Host "Foundation setup complete!" -ForegroundColor Green
}

# Testing phase
if ($Test) {
    Write-Host "Running tests..." -ForegroundColor Yellow
    
    # Run unit tests
    Write-Host "Running unit tests..." -ForegroundColor Cyan
    Push-Location $ProjectPath
    dotnet test tests/TestNest.Admin.UnitTests/TestNest.Admin.UnitTests.csproj --configuration Release --logger trx --collect:"XPlat Code Coverage"
    
    # Run integration tests
    Write-Host "Running integration tests..." -ForegroundColor Cyan
    dotnet test tests/TestNest.Admin.IntegrationTests/TestNest.Admin.IntegrationTests.csproj --configuration Release --logger trx
    
    # Run API tests
    Write-Host "Running API tests..." -ForegroundColor Cyan
    # Add your API testing framework here
    
    Write-Host "All tests completed!" -ForegroundColor Green
}

# GitHub commit phase
if ($Commit) {
    Write-Host "Committing to GitHub..." -ForegroundColor Yellow
    
    Push-Location $ProjectPath
    
    # Check if git is initialized
    if (!(Test-Path ".git")) {
        Write-Host "Initializing git repository..." -ForegroundColor Cyan
        git init
        git remote add origin $GitHubRepo
    }
    
    # Stage all changes
    Write-Host "Staging changes..." -ForegroundColor Cyan
    git add .
    
    # Create commit
    $commitMessage = Read-Host -Prompt "Enter commit message (e.g., feat(auth): implement JWT authentication)"
    git commit -m $commitMessage
    
    # Push to GitHub
    Write-Host "Pushing to GitHub..." -ForegroundColor Cyan
    git push origin main
    
    Write-Host "Changes committed to GitHub!" -ForegroundColor Green
}

# Update Azure DevOps Board
if ($UpdateBoard) {
    Write-Host "Updating Azure DevOps board..." -ForegroundColor Yellow
    
    # Update work items based on current phase
    $workItemsToUpdate = @{
        "Sprint0" = @(822, 823, 824, 825, 826, 827, 828, 829)
        "Sprint1" = @(850, 877, 878, 879, 1045, 1072, 1073, 1074, 1048, 1049, 1050)
    }
    
    foreach ($phase in $workItemsToUpdate.Keys) {
        if ($Phase -eq $phase) {
            $items = $workItemsToUpdate[$phase]
            
            Write-Host "Updating work items for $phase..." -ForegroundColor Cyan
            
            foreach ($itemId in $items) {
                # Update work item state to "In Progress" or "Done" based on implementation
                az boards work-item update `
                    --id $itemId `
                    --state "In Progress" `
                    --fields "Microsoft.VSTS.Common.Activity=Development" | Out-Null
                
                Write-Host "  Updated work item $itemId" -ForegroundColor Gray
            }
        }
    }
    
    Write-Host "Board updated!" -ForegroundColor Green
}

# Create documentation
Write-Host "Generating documentation..." -ForegroundColor Yellow

# Create API documentation
Write-Host "Generating API documentation..." -ForegroundColor Cyan
Push-Location $ProjectPath/src/TestNest.Admin.API
dotnet swagger --output ../docs/swagger.json

# Create architecture documentation
Write-Host "Creating architecture documentation..." -ForegroundColor Cyan
$architectureDoc = @"
# CQRS API Architecture

## Overview
This document describes the architecture of the CQRS API implementation.

## Components

### API Layer
- Controllers: Handle HTTP requests and responses
- Middleware: Cross-cutting concerns (authentication, logging, error handling)
- DTOs: Data transfer objects for API communication

### Application Layer
- Commands: Request objects for write operations
- Queries: Request objects for read operations
- Handlers: Process commands and queries
- Dispatcher: Routes commands/queries to appropriate handlers

### Domain Layer
- Entities: Core business objects
- Value Objects: Immutable domain concepts
- Aggregates: Consistency boundaries
- Events: Domain events

### Infrastructure Layer
- Repositories: Data access implementations
- External Services: Third-party integrations
- Persistence: Database context

## Patterns Implemented

### CQRS
- Command Query Responsibility Segregation
- Separate read and write models
- Optimized for specific operations

### Clean Architecture
- Dependency Inversion
- Single Responsibility
- Open/Closed Principle
- Interface Segregation
- Dependency Injection

## Technology Stack

- .NET 6
- ASP.NET Core
- Entity Framework Core
- MediatR
- AutoMapper
- Swagger/OpenAPI
- xUnit
- FluentAssertions
"@

$architectureDoc | Out-File -FilePath "$ProjectPath/docs/architecture.md" -Encoding UTF8

Write-Host "Documentation generated!" -ForegroundColor Green

# Create status report
$statusReport = @"
# Implementation Status Report

## Phase: $Phase
## Date: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")

## Completed Tasks:
- [List of completed tasks based on work item updates]

## Test Results:
- Unit Tests: [Results]
- Integration Tests: [Results]
- API Tests: [Results]
- Code Coverage: [Percentage]%

## Issues Found:
- [List of any issues found during testing]

## Next Steps:
- [Next immediate actions to take]

## GitHub Commits:
- [Commit hash and message]
"@

$statusReport | Out-File -FilePath "$ProjectPath/docs/status-report.md" -Encoding UTF8

Write-Host "================================" -ForegroundColor Magenta
Write-Host "Script execution complete!" -ForegroundColor Green
Write-Host "================================" -ForegroundColor Magenta
Write-Host ""
Write-Host "Next actions:" -ForegroundColor Cyan
Write-Host "1. Review generated documentation" -ForegroundColor White
Write-Host "2. Run tests with: .\scripts\implement-and-test.ps1 -Test" -ForegroundColor White
Write-Host "3. Commit changes with: .\scripts\implement-and-test.ps1 -Commit" -ForegroundColor White
Write-Host "4. Update board with: .\scripts\implement-and-test.ps1 -UpdateBoard" -ForegroundColor White
Write-Host ""