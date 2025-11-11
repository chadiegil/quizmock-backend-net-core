#!/bin/bash

# Run tests using Docker (no .NET SDK installation required)

echo "========================================="
echo "Running Tests with Docker"
echo "========================================="
echo ""

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${YELLOW}Building and running tests in Docker...${NC}"
echo ""

# Run tests in Docker container
docker run --rm \
  -v "$(pwd):/src" \
  -w /src/QuizMockApi.Tests \
  mcr.microsoft.com/dotnet/sdk:8.0 \
  bash -c "dotnet restore && dotnet test --no-restore --logger 'console;verbosity=normal'"

TEST_EXIT_CODE=$?

echo ""
if [ $TEST_EXIT_CODE -eq 0 ]; then
    echo -e "${GREEN}✓ All tests passed!${NC}"
else
    echo -e "${RED}✗ Some tests failed${NC}"
fi

echo ""
echo "========================================="

exit $TEST_EXIT_CODE
