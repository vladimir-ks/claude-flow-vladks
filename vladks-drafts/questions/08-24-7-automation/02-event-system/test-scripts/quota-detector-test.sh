#!/usr/bin/env bash
#
# quota-detector-test.sh - Test Quota Error Pattern Detection
#
# Purpose: Validate regex patterns detect all quota/rate limit errors
# Usage: ./quota-detector-test.sh [test-file]
# Input: Sample error messages (one per line) or stdin
# Output: Detection results with extracted resume times
#
# Test categories:
# - Rolling quota (5-hour window)
# - Daily quota
# - Rate limit (429)
# - Monthly limit
#
# Example:
#   echo "Claude AI usage limit reached. Try again at 2025-10-08T15:30:00Z" | ./quota-detector-test.sh

set -euo pipefail

# Color output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Quota error patterns (regex)
declare -A PATTERNS=(
  ["rolling_quota"]="Claude AI usage limit reached.*Try again at ([0-9T:Z-]+)"
  ["daily_quota"]="daily usage limit.*resume.*([0-9T:Z-]+)"
  ["rate_limit"]="rate_limit_error|429.*retry after ([0-9]+)"
  ["monthly_quota"]="monthly.*limit.*exceeded"
  ["overload"]="overloaded_error|capacity"
)

# Test function
test_pattern() {
  local message="$1"
  local detected=false
  local pattern_name=""
  local resume_time=""

  for name in "${!PATTERNS[@]}"; do
    pattern="${PATTERNS[$name]}"

    if echo "$message" | grep -qiE "$pattern"; then
      detected=true
      pattern_name="$name"

      # Try to extract resume time
      if [[ "$message" =~ ([0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z) ]]; then
        resume_time="${BASH_REMATCH[1]}"
      elif [[ "$message" =~ retry\ after\ ([0-9]+) ]]; then
        # Calculate resume time from seconds
        seconds="${BASH_REMATCH[1]}"
        resume_time="in ${seconds}s"
      fi

      break
    fi
  done

  # Output result
  if [ "$detected" = true ]; then
    echo -e "${GREEN}✓ DETECTED${NC} ($pattern_name)"
    echo "  Message: $message"
    if [ -n "$resume_time" ]; then
      echo -e "  Resume: ${YELLOW}$resume_time${NC}"
    else
      echo "  Resume: Unable to extract"
    fi
  else
    echo -e "${RED}✗ NOT DETECTED${NC}"
    echo "  Message: $message"
  fi
  echo ""
}

# Main execution
echo "Quota Error Pattern Detection Test"
echo "===================================="
echo ""

# Read from file or stdin
if [ $# -gt 0 ] && [ -f "$1" ]; then
  echo "Reading from file: $1"
  echo ""
  while IFS= read -r line; do
    test_pattern "$line"
  done < "$1"
elif [ -t 0 ]; then
  # Interactive mode - test sample messages
  echo "Testing built-in sample messages..."
  echo ""

  test_pattern "Claude AI usage limit reached. Try again at 2025-10-08T15:30:00Z"
  test_pattern "Error: daily usage limit exceeded. Resume at 2025-10-09T00:00:00Z"
  test_pattern "rate_limit_error: retry after 3600 seconds"
  test_pattern "429 Too Many Requests - retry after 60"
  test_pattern "monthly usage limit exceeded for your plan"
  test_pattern "overloaded_error: please try again"
  test_pattern "This is a normal error message"
else
  # Pipe mode - read from stdin
  while IFS= read -r line; do
    test_pattern "$line"
  done
fi

echo "Test Complete"
echo "============="
echo ""
echo "Pattern Coverage:"
for name in "${!PATTERNS[@]}"; do
  echo "  - $name: ${PATTERNS[$name]}"
done

exit 0
