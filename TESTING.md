# Testing Guide

## Quick Start

```bash
# Run all tests
dotnet test

# Run tests from QuizMockApi.Tests directory
cd QuizMockApi.Tests
dotnet test
```

## Test Project Structure

```
QuizMockApi.Tests/
├── Controllers/              # Unit tests for controllers
│   └── AuthControllerTests.cs
│       ├── Register_WithValidData_ReturnsOkWithToken
│       ├── Register_WithExistingEmail_ReturnsBadRequest
│       ├── Register_WithWeakPassword_ReturnsBadRequest
│       ├── Login_WithValidCredentials_ReturnsOkWithToken
│       ├── Login_WithInvalidEmail_ReturnsUnauthorized
│       └── Login_WithInvalidPassword_ReturnsUnauthorized
│
├── Services/                 # Unit tests for services
│   └── TokenServiceTests.cs
│       ├── GenerateToken_WithValidUser_ReturnsValidJwtToken
│       ├── GenerateToken_ShouldIncludeUserClaims
│       ├── GenerateToken_ShouldSetCorrectExpiry
│       ├── GenerateToken_WithMissingSecretKey_ThrowsException
│       └── GenerateToken_MultipleCalls_GeneratesDifferentTokens
│
├── Integration/              # Integration tests
│   └── AuthIntegrationTests.cs
│       ├── Register_WithValidData_ReturnsSuccessAndToken
│       ├── Register_WithDuplicateEmail_ReturnsBadRequest
│       ├── Login_AfterRegistration_ReturnsSuccessAndToken
│       ├── Login_WithInvalidCredentials_ReturnsUnauthorized
│       ├── GetMe_WithValidToken_ReturnsUserInfo
│       ├── GetMe_WithoutToken_ReturnsUnauthorized
│       └── GetMe_WithInvalidToken_ReturnsUnauthorized
│
└── Helpers/                  # Test utilities
    └── IntegrationTestBase.cs
```

## Running Tests

### All Tests
```bash
dotnet test
```

### With Detailed Output
```bash
dotnet test --logger "console;verbosity=detailed"
```

### Specific Test Class
```bash
# Run only AuthControllerTests
dotnet test --filter "FullyQualifiedName~AuthControllerTests"

# Run only TokenServiceTests
dotnet test --filter "FullyQualifiedName~TokenServiceTests"

# Run only Integration tests
dotnet test --filter "FullyQualifiedName~Integration"
```

### Specific Test Method
```bash
dotnet test --filter "FullyQualifiedName~Register_WithValidData_ReturnsOkWithToken"
```

### With Code Coverage
```bash
dotnet test --collect:"XPlat Code Coverage"
```

## Test Types

### 1. Unit Tests
Tests individual components in isolation using mocks.

**Example: Controller Test**
```csharp
[Fact]
public async Task Register_WithValidData_ReturnsOkWithToken()
{
    // Arrange - Setup mocks
    _mockUserManager.Setup(x => x.FindByEmailAsync(request.Email))
        .ReturnsAsync((ApplicationUser)null!);

    // Act - Call the method
    var result = await _controller.Register(request);

    // Assert - Verify result
    result.Should().BeOfType<OkObjectResult>();
}
```

### 2. Integration Tests
Tests complete API flows from HTTP request to response.

**Example: Integration Test**
```csharp
[Fact]
public async Task Register_WithValidData_ReturnsSuccessAndToken()
{
    // Arrange
    var request = new RegisterRequest { ... };

    // Act - Make actual HTTP request
    var response = await Client.PostAsJsonAsync("/api/auth/register", request);

    // Assert - Check HTTP response
    response.StatusCode.Should().Be(HttpStatusCode.OK);
}
```

## Adding New Tests

### Step 1: Choose Test Type

- **Unit Test**: Testing business logic in isolation
- **Integration Test**: Testing complete user workflows

### Step 2: Create Test File

```bash
# For unit tests
touch QuizMockApi.Tests/Services/MyNewServiceTests.cs

# For integration tests
touch QuizMockApi.Tests/Integration/MyNewFeatureTests.cs
```

### Step 3: Write Tests

```csharp
using FluentAssertions;
using Xunit;

namespace QuizMockApi.Tests.Services;

public class MyNewServiceTests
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

    [Theory]
    [InlineData("input1", "expected1")]
    [InlineData("input2", "expected2")]
    public void MyMethod_WithDifferentInputs_ReturnsCorrectResults(
        string input, string expected)
    {
        // Arrange
        var service = new MyService();

        // Act
        var result = service.MyMethod(input);

        // Assert
        result.Should().Be(expected);
    }
}
```

## Test Examples

### Testing Success Cases
```csharp
[Fact]
public async Task Action_WithValidInput_ReturnsSuccess()
{
    // Test that valid input produces expected result
}
```

### Testing Error Cases
```csharp
[Fact]
public async Task Action_WithInvalidInput_ReturnsError()
{
    // Test that invalid input is properly handled
}
```

### Testing Edge Cases
```csharp
[Theory]
[InlineData(null)]
[InlineData("")]
[InlineData("   ")]
public async Task Action_WithEmptyInput_HandlesGracefully(string input)
{
    // Test edge cases and boundary conditions
}
```

### Testing Exceptions
```csharp
[Fact]
public void Action_WithBadData_ThrowsException()
{
    // Arrange
    var service = new MyService();

    // Act & Assert
    Assert.Throws<InvalidOperationException>(() =>
        service.DangerousMethod());
}
```

## Best Practices

### 1. Test Naming
Use descriptive names: `MethodName_Scenario_ExpectedBehavior`

✅ Good:
```csharp
[Fact]
public async Task Register_WithExistingEmail_ReturnsBadRequest()
```

❌ Bad:
```csharp
[Fact]
public async Task Test1()
```

### 2. AAA Pattern
Structure tests with Arrange, Act, Assert:

```csharp
[Fact]
public async Task MyTest()
{
    // Arrange - Setup
    var input = "test";

    // Act - Execute
    var result = Method(input);

    // Assert - Verify
    result.Should().Be("expected");
}
```

### 3. One Test, One Thing
Each test should verify one specific behavior:

✅ Good:
```csharp
[Fact]
public void Add_TwoNumbers_ReturnsSum() { ... }

[Fact]
public void Add_NullInput_ThrowsException() { ... }
```

❌ Bad:
```csharp
[Fact]
public void Add_TestsEverything()
{
    // Tests sum
    // Tests null
    // Tests overflow
    // ...
}
```

### 4. Use FluentAssertions
More readable than traditional assertions:

✅ Good:
```csharp
result.Should().Be("expected");
response.StatusCode.Should().Be(HttpStatusCode.OK);
user.Email.Should().NotBeNullOrEmpty();
```

❌ Less readable:
```csharp
Assert.Equal("expected", result);
Assert.Equal(HttpStatusCode.OK, response.StatusCode);
Assert.NotNull(user.Email);
```

## Continuous Integration

### GitHub Actions Example
```yaml
name: Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Setup .NET
        uses: actions/setup-dotnet@v3
        with:
          dotnet-version: '8.0.x'
      - name: Restore dependencies
        run: dotnet restore
      - name: Build
        run: dotnet build --no-restore
      - name: Test
        run: dotnet test --no-build --verbosity normal
```

## Debugging Tests

### Visual Studio Code
1. Install C# Dev Kit extension
2. Open Test Explorer
3. Right-click test → Debug Test

### Command Line
```bash
# Run with detailed output
dotnet test --logger "console;verbosity=detailed"

# Run single test with filter
dotnet test --filter "DisplayName~MySpecificTest"
```

## Future Test Ideas

### Authentication & Authorization
- [ ] Test password reset flow
- [ ] Test email confirmation
- [ ] Test refresh tokens
- [ ] Test token expiration
- [ ] Test role-based authorization

### Security
- [ ] Test SQL injection protection
- [ ] Test XSS prevention
- [ ] Test CSRF protection
- [ ] Test rate limiting
- [ ] Test input validation

### Performance
- [ ] Load testing
- [ ] Stress testing
- [ ] Response time benchmarks

### Database
- [ ] Test migrations
- [ ] Test data persistence
- [ ] Test transactions
- [ ] Test concurrent access

## Resources

- [xUnit Documentation](https://xunit.net/)
- [Moq Documentation](https://github.com/moq/moq4)
- [FluentAssertions](https://fluentassertions.com/)
- [ASP.NET Core Testing](https://learn.microsoft.com/en-us/aspnet/core/test/)

## Getting Help

- Review existing tests in `QuizMockApi.Tests/`
- Check test output for error messages
- Use `--logger "console;verbosity=detailed"` for more info
- See [QuizMockApi.Tests/README.md](QuizMockApi.Tests/README.md) for detailed documentation
