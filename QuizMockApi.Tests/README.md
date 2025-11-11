# QuizMock API Tests

Comprehensive test suite for the QuizMock API using xUnit, Moq, and FluentAssertions.

## Test Structure

```
QuizMockApi.Tests/
├── Controllers/          # Controller unit tests
│   └── AuthControllerTests.cs
├── Services/            # Service unit tests
│   └── TokenServiceTests.cs
├── Integration/         # Integration tests
│   └── AuthIntegrationTests.cs
├── Helpers/            # Test utilities
│   └── IntegrationTestBase.cs
└── README.md           # This file
```

## Test Types

### Unit Tests
Tests individual components in isolation using mocks:
- **Controllers**: Test controller logic without dependencies
- **Services**: Test service logic without external dependencies

### Integration Tests
Tests the complete API flow from HTTP request to response:
- Uses in-memory database
- Tests actual endpoints
- Validates full request/response cycle

## Running Tests

### Run All Tests
```bash
dotnet test
```

### Run with Detailed Output
```bash
dotnet test --logger "console;verbosity=detailed"
```

### Run Specific Test Class
```bash
dotnet test --filter "FullyQualifiedName~AuthControllerTests"
```

### Run Specific Test Method
```bash
dotnet test --filter "FullyQualifiedName~Register_WithValidData_ReturnsOkWithToken"
```

### Generate Code Coverage
```bash
dotnet test --collect:"XPlat Code Coverage"
```

## Writing New Tests

### Unit Test Example

```csharp
using FluentAssertions;
using Xunit;

namespace QuizMockApi.Tests.Services;

public class MyServiceTests
{
    [Fact]
    public void MyMethod_WithValidInput_ReturnsExpectedResult()
    {
        // Arrange
        var service = new MyService();
        var input = "test";

        // Act
        var result = service.MyMethod(input);

        // Assert
        result.Should().Be("expected");
    }
}
```

### Integration Test Example

```csharp
using System.Net.Http.Json;
using QuizMockApi.Tests.Helpers;
using Xunit;

namespace QuizMockApi.Tests.Integration;

public class MyEndpointTests : IntegrationTestBase
{
    [Fact]
    public async Task MyEndpoint_ReturnsSuccess()
    {
        // Arrange
        var request = new MyRequest { Data = "test" };

        // Act
        var response = await Client.PostAsJsonAsync("/api/my-endpoint", request);

        // Assert
        response.StatusCode.Should().Be(HttpStatusCode.OK);
    }
}
```

## Test Categories

### Controller Tests (`Controllers/AuthControllerTests.cs`)
- ✅ User registration with valid data
- ✅ Registration with existing email
- ✅ Registration with weak password
- ✅ Login with valid credentials
- ✅ Login with invalid email
- ✅ Login with invalid password

### Service Tests (`Services/TokenServiceTests.cs`)
- ✅ JWT token generation
- ✅ Token includes correct claims
- ✅ Token has correct expiry
- ✅ Throws exception without secret key
- ✅ Generates unique tokens

### Integration Tests (`Integration/AuthIntegrationTests.cs`)
- ✅ End-to-end user registration
- ✅ Duplicate email validation
- ✅ Complete login flow
- ✅ Invalid credentials handling
- ✅ Protected endpoint access with token
- ✅ Protected endpoint without token
- ✅ Protected endpoint with invalid token

## Testing Tools

### xUnit
- Test framework for .NET
- [Documentation](https://xunit.net/)

### Moq
- Mocking framework for creating test doubles
- [Documentation](https://github.com/moq/moq4)

### FluentAssertions
- Fluent API for test assertions
- [Documentation](https://fluentassertions.com/)

### WebApplicationFactory
- Integration testing for ASP.NET Core
- [Documentation](https://learn.microsoft.com/en-us/aspnet/core/test/integration-tests)

## Best Practices

1. **Use descriptive test names**: `MethodName_Scenario_ExpectedBehavior`
2. **Follow AAA pattern**: Arrange, Act, Assert
3. **One assertion per test**: Test one thing at a time
4. **Use FluentAssertions**: More readable assertions
5. **Mock external dependencies**: Keep tests isolated
6. **Use integration tests for workflows**: Test complete user flows
7. **Clean up resources**: Dispose properly in integration tests

## Adding New Tests

### For New Controllers

1. Create a new file in `Controllers/`
2. Name it `{ControllerName}Tests.cs`
3. Mock dependencies
4. Write tests for each action method

### For New Services

1. Create a new file in `Services/`
2. Name it `{ServiceName}Tests.cs`
3. Test all public methods
4. Test edge cases and error handling

### For New Endpoints

1. Add tests to `Integration/`
2. Inherit from `IntegrationTestBase`
3. Test success and failure scenarios
4. Test authentication/authorization

## Continuous Integration

Tests can be integrated into CI/CD pipelines:

```yaml
# GitHub Actions example
- name: Run tests
  run: dotnet test --logger trx --results-directory TestResults

- name: Upload test results
  uses: actions/upload-artifact@v3
  with:
    name: test-results
    path: TestResults
```

## Debugging Tests

### In Visual Studio Code
1. Install C# extension
2. Set breakpoint in test
3. Use Test Explorer to debug

### In Visual Studio
1. Right-click test method
2. Select "Debug Test(s)"

### From Command Line
```bash
# Run test with debugging
dotnet test --filter "TestName" --logger "console;verbosity=detailed"
```

## Future Test Ideas

- [ ] Add tests for password reset functionality
- [ ] Add tests for email confirmation
- [ ] Add tests for refresh tokens
- [ ] Add tests for role-based authorization
- [ ] Add performance tests
- [ ] Add load tests
- [ ] Add security tests (SQL injection, XSS, etc.)
- [ ] Add API contract tests
- [ ] Add mutation testing

## Resources

- [xUnit Documentation](https://xunit.net/)
- [Moq Quick Start](https://github.com/moq/moq4/wiki/Quickstart)
- [FluentAssertions](https://fluentassertions.com/introduction)
- [ASP.NET Core Testing](https://learn.microsoft.com/en-us/aspnet/core/test/)
