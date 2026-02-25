#!/bin/bash
# validate-spec.sh
# Purpose: Validate OpenAPI/AsyncAPI specs locally before commit
# Usage: ./validate-spec.sh [spec-file-or-directory]

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default spec directory
SPEC_DIR="${1:-specs}"

echo -e "${BLUE}🔍 SDD Spec Validation${NC}"
echo "================================"

# Check if spec directory exists
if [ ! -d "$SPEC_DIR" ] && [ ! -f "$SPEC_DIR" ]; then
  echo -e "${RED}❌ Error: $SPEC_DIR not found${NC}"
  exit 1
fi

# Function to check if command exists
command_exists() {
  command -v "$1" >/dev/null 2>&1
}

# Install dependencies if needed
echo -e "${BLUE}📦 Checking dependencies...${NC}"

if ! command_exists spectral; then
  echo -e "${YELLOW}⚠️  Spectral not found. Installing...${NC}"
  npm install -g @stoplight/spectral-cli
fi

if ! command_exists swagger-cli; then
  echo -e "${YELLOW}⚠️  Swagger CLI not found. Installing...${NC}"
  npm install -g @apidevtools/swagger-cli
fi

if ! command_exists audit-api; then
  echo -e "${YELLOW}⚠️  42Crunch not found. Installing...${NC}"
  npm install -g @42crunch/api-security-audit
fi

echo ""

# Find all spec files
if [ -f "$SPEC_DIR" ]; then
  SPEC_FILES=("$SPEC_DIR")
else
  SPEC_FILES=($(find "$SPEC_DIR" -name "*.yaml" -o -name "*.yml"))
fi

if [ ${#SPEC_FILES[@]} -eq 0 ]; then
  echo -e "${RED}❌ No spec files found${NC}"
  exit 1
fi

echo -e "${GREEN}✅ Found ${#SPEC_FILES[@]} spec file(s)${NC}"
echo ""

VALIDATION_FAILED=0

# Validate each spec
for spec in "${SPEC_FILES[@]}"; do
  echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
  echo -e "${BLUE}📋 Validating: $spec${NC}"
  echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
  
  # Step 1: Schema validation
  echo -e "${YELLOW}Step 1/3: Schema validation...${NC}"
  
  if grep -q "openapi:" "$spec"; then
    if swagger-cli validate "$spec" 2>&1; then
      echo -e "${GREEN}✅ OpenAPI schema valid${NC}"
    else
      echo -e "${RED}❌ OpenAPI schema validation failed${NC}"
      VALIDATION_FAILED=1
    fi
  elif grep -q "asyncapi:" "$spec"; then
    if asyncapi validate "$spec" 2>&1; then
      echo -e "${GREEN}✅ AsyncAPI schema valid${NC}"
    else
      echo -e "${RED}❌ AsyncAPI schema validation failed${NC}"
      VALIDATION_FAILED=1
    fi
  else
    echo -e "${YELLOW}⚠️  Unknown spec type (not OpenAPI or AsyncAPI)${NC}"
  fi
  
  echo ""
  
  # Step 2: Linting with Spectral
  echo -e "${YELLOW}Step 2/3: Linting with Spectral...${NC}"
  
  if spectral lint "$spec" --fail-severity warn 2>&1; then
    echo -e "${GREEN}✅ Spectral linting passed${NC}"
  else
    echo -e "${RED}❌ Spectral linting failed${NC}"
    VALIDATION_FAILED=1
  fi
  
  echo ""
  
  # Step 3: Security audit (only for OpenAPI)
  if grep -q "openapi:" "$spec"; then
    echo -e "${YELLOW}Step 3/3: Security audit...${NC}"
    
    if audit-api "$spec" --min-score 70 2>&1; then
      echo -e "${GREEN}✅ Security audit passed (score >= 70)${NC}"
    else
      echo -e "${YELLOW}⚠️  Security score below 70 (review recommended)${NC}"
      # Don't fail build for security score, just warn
    fi
  else
    echo -e "${YELLOW}Step 3/3: Security audit skipped (AsyncAPI)${NC}"
  fi
  
  echo ""
done

echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}📊 Validation Summary${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

if [ $VALIDATION_FAILED -eq 0 ]; then
  echo -e "${GREEN}✅ All validations passed!${NC}"
  echo ""
  echo "✨ Your specs are ready for commit!"
  exit 0
else
  echo -e "${RED}❌ Some validations failed${NC}"
  echo ""
  echo "Please fix the issues above before committing."
  exit 1
fi
