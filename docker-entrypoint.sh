#!/bin/bash
set -e

echo "Starting QuizMock API..."

# The application will automatically apply migrations on startup
# This is configured in Program.cs with context.Database.Migrate()

echo "Starting application..."
exec dotnet /app/QuizMockApi.dll
