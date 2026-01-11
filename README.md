# CQRS Clean Architecture API

A clean architecture implementation of CQRS pattern with .NET 6, following best practices for maintainability, testability, and scalability.

## 🏗️ Architecture Overview

```
┌─────────────────────────────────────────────────────────┐
│                 Presentation Layer                │
│  ┌─────────────┬─────────────────────┐    │
│  │ Controllers  │ Middleware        │    │
│  │             │                  │    │
│  └─────────────┴─────────────────────┘    │
├─────────────────────────────────────────────────┤
│              Application Layer                   │
│  ┌─────────────┬─────────────────────┐    │
│  │ Commands    │ Queries           │    │
│  │             │                  │    │
│  └─────────────┴─────────────────────┘    │
├─────────────────────────────────────────────────┤
│                Domain Layer                    │
│  ┌─────────────┬─────────────────────┐    │
│  │ Entities    │ Value Objects      │    │
│  │             │                  │    │
│  └─────────────┴─────────────────────┘    │
├─────────────────────────────────────────────────┤
│            Infrastructure Layer                 │
│  ┌─────────────┬─────────────────────┐    │
│  │Repositories │ External Services   │    │
│  │             │                  │    │
│  └─────────────┴─────────────────────┘    │
└─────────────────────────────────────────────────┘
```

## 🚀 Getting Started

### Prerequisites
- .NET 6.0 SDK
- Visual Studio 2022 or Visual Studio Code
- SQL Server (or compatible database)
- Docker (optional)

### Installation

1. Clone the repository
   ```bash
   git clone https://github.com/yourusername/CQRSCleanApi.git
   cd CQRSCleanApi
   ```

2. Restore dependencies
   ```bash
   dotnet restore
   ```

3. Update database connection string in `appsettings.json`
   ```json
   {
     "ConnectionStrings": {
       "DefaultConnection": "Server=your_server;Database=CQRSCleanApi;Trusted_Connection=True;"
     }
   ```

4. Run the application
   ```bash
   dotnet run --project src/TestNest.Admin.API
   ```

## 📊 Project Structure

```
CQRSCleanApi/
├── src/
│   ├── TestNest.Admin.API/              # Presentation Layer
│   │   ├── Controllers/              # API Controllers
│   │   ├── Middleware/              # Cross-cutting concerns
│   │   ├── Exceptions/              # Custom exceptions
│   │   └── Helpers/                 # Utility classes
│   ├── TestNest.Admin.Application/     # Application Layer
│   │   ├── CQRS/                   # Commands, Queries, Handlers
│   │   ├── Contracts/               # Interfaces and DTOs
│   │   └── ServiceRegistration.cs  # DI configuration
│   ├── TestNest.Admin.Domain/          # Domain Layer
│   │   ├── Entities/                 # Domain entities
│   │   ├── ValueObjects/             # Value objects
│   │   ├── Aggregates/              # Aggregates
│   │   └── Events/                  # Domain events
│   └── TestNest.Admin.Infrastructure/  # Infrastructure Layer
│       ├── Persistence/              # Data access
│       ├── ExternalServices/         # Third-party integrations
│       └── Repositories/            # Repository implementations
├── tests/
│   ├── TestNest.Admin.UnitTests/      # Unit tests
│   ├── TestNest.Admin.IntegrationTests/ # Integration tests
│   └── TestNest.Admin.E2ETests/    # End-to-end tests
├── docs/                              # Documentation
├── scripts/                           # Automation scripts
└── azure-pipelines/                    # CI/CD pipelines
```

## 🔧 Technologies Used

### Core Framework
- **.NET 6.0** - Latest .NET platform
- **ASP.NET Core** - Web framework
- **Entity Framework Core** - ORM
- **MediatR** - Mediator pattern implementation

### Testing
- **xUnit** - Unit testing framework
- **FluentAssertions** - Assertion library
- **Moq** - Mocking framework
- **ASP.NET Core Testing** - Integration testing

### Infrastructure
- **SQL Server** - Primary database
- **Redis** - Caching (optional)
- **Azure DevOps** - CI/CD
- **Docker** - Containerization

## 🧪 Testing

### Running Tests

```bash
# Run all tests
dotnet test

# Run specific test project
dotnet test tests/TestNest.Admin.UnitTests

# Run with coverage
dotnet test --collect:"XPlat Code Coverage"
```

### Test Structure

```
tests/
├── TestNest.Admin.UnitTests/
│   ├── Commands/              # Command handler tests
│   ├── Queries/               # Query handler tests
│   └── Common/                # Shared test utilities
├── TestNest.Admin.IntegrationTests/
│   ├── Controllers/           # API endpoint tests
│   ├── Repositories/          # Data access tests
│   └── Fixtures/             # Test data fixtures
└── TestNest.Admin.E2ETests/
    ├── Scenarios/             # User workflow tests
    └── Pages/                # Page object tests
```

## 📚 API Documentation

### Swagger/OpenAPI
- Access at: `/swagger`
- Interactive UI available
- Full API documentation with examples

### Key Endpoints

#### Employee Management
- `GET /api/employees` - Get all employees
- `GET /api/employees/{id}` - Get employee by ID
- `POST /api/employees` - Create new employee
- `PUT /api/employees/{id}` - Update employee
- `DELETE /api/employees/{id}` - Delete employee

#### Establishment Management
- `GET /api/establishments` - Get all establishments
- `GET /api/establishments/{id}` - Get establishment by ID
- `POST /api/establishments` - Create new establishment
- `PUT /api/establishments/{id}` - Update establishment
- `DELETE /api/establishments/{id}` - Delete establishment

## 🔐 Security

### Authentication & Authorization
- JWT-based authentication
- Role-based access control
- Secure API endpoints

### Best Practices
- Input validation on all endpoints
- Rate limiting implementation
- CORS configuration
- Security headers

## 🚀 Deployment

### Azure DevOps CI/CD
- Automated builds on push/PR
- Multi-environment deployment
- Automated testing
- Code quality gates

### Environment Configuration
- Development: `appsettings.Development.json`
- Staging: `appsettings.Staging.json`
- Production: `appsettings.json`

## 📈 Performance

### Optimization Strategies
- Database query optimization
- Caching with Redis
- Response compression
- Async processing

### Monitoring
- Application logging with Serilog
- Performance metrics
- Health check endpoints
- Error tracking

## 🔄 Development Workflow

### Git Flow
1. `main` - Production-ready code
2. `develop` - Integration branch
3. `feature/*` - Feature branches
4. `hotfix/*` - Emergency fixes

### Commit Convention
```
type(scope): description

Types:
- feat: New feature
- fix: Bug fix
- docs: Documentation
- style: Code style
- refactor: Code refactoring
- test: Testing
- chore: Maintenance

Examples:
- feat(auth): implement JWT authentication
- fix(employees): resolve null reference issue
- docs(api): update API documentation
```

### Pull Request Process
1. Create feature branch from `develop`
2. Implement changes with tests
3. Create PR to `develop`
4. Automated checks: build, test, code analysis
5. Code review required
6. Merge to `develop`

## 📋 Sprint Planning

### Current Sprint Status
See [Azure DevOps Board](https://dev.azure.com/tengtium-io/CQRSCleanApi-Improvements/_boards) for current sprint status.

### Sprint Structure
- **Sprint 0**: Foundation & Setup (1 week)
- **Sprint 1**: Code Quality & Security (2 weeks)
- **Sprint 2**: Testing & Monitoring (2 weeks)
- **Sprint 3**: Performance & Caching (2 weeks)
- **Sprint 4**: API Design & Documentation (2 weeks)
- **Sprint 5**: Advanced Features & Finalization (2 weeks)

## 🤝 Contributing

### How to Contribute
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Update documentation
7. Submit a pull request

### Code Style Guidelines
- Follow C# coding conventions
- Use meaningful variable names
- Add XML documentation for public APIs
- Keep methods small and focused
- Write unit tests for all new code

## 📄 Documentation

### Architecture Decisions
See [Architecture Documentation](docs/architecture.md) for detailed design decisions and rationale.

### API Documentation
See [API Documentation](docs/api/) for detailed endpoint documentation with examples.

## 🐛 Issue Reporting

### Bug Reports
Please include:
- Description of the issue
- Steps to reproduce
- Expected vs actual behavior
- Environment details
- Screenshots if applicable

### Feature Requests
Please include:
- Problem statement
- Proposed solution
- Acceptance criteria
- Business value

## 📞 Support

For questions or support:
- Create an issue in GitHub
- Contact the development team
- Check documentation first

## 📜 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- .NET team for the excellent framework
- MediatR for the mediator pattern
- xUnit for the testing framework
- The open-source community for contributions and inspiration
