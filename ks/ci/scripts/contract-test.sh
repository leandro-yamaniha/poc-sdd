#!/bin/bash
# contract-test.sh
# Purpose: Run contract tests to verify implementation matches OpenAPI spec
# Usage: ./contract-test.sh [spec-file] [base-url] [tech-stack]

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default values
SPEC_FILE="${1:-specs/api.yaml}"
BASE_URL="${2:-http://localhost:3000}"
TECH_STACK="${3:-auto}"  # auto, node, python, java

echo -e "${BLUE}📋 SDD Contract Testing${NC}"
echo "================================"
echo "Spec: $SPEC_FILE"
echo "URL:  $BASE_URL"
echo "Tech: $TECH_STACK"
echo ""

# Check if spec exists
if [ ! -f "$SPEC_FILE" ]; then
  echo -e "${RED}❌ Error: Spec file not found: $SPEC_FILE${NC}"
  exit 1
fi

# Auto-detect tech stack if needed
if [ "$TECH_STACK" = "auto" ]; then
  if [ -f "package.json" ]; then
    TECH_STACK="node"
  elif [ -f "requirements.txt" ] || [ -f "pyproject.toml" ]; then
    TECH_STACK="python"
  elif [ -f "pom.xml" ] || [ -f "build.gradle" ]; then
    TECH_STACK="java"
  else
    echo -e "${YELLOW}⚠️  Could not auto-detect tech stack. Defaulting to Dredd.${NC}"
    TECH_STACK="node"
  fi
  echo -e "${BLUE}🔍 Detected tech stack: $TECH_STACK${NC}"
  echo ""
fi

# Function to check if command exists
command_exists() {
  command -v "$1" >/dev/null 2>&1
}

# Function to wait for service to be ready
wait_for_service() {
  local url=$1
  local max_attempts=30
  local attempt=1
  
  echo -e "${YELLOW}⏳ Waiting for service at $url...${NC}"
  
  while [ $attempt -le $max_attempts ]; do
    if curl -sf "$url" > /dev/null 2>&1 || curl -sf "${url}/health" > /dev/null 2>&1; then
      echo -e "${GREEN}✅ Service is ready${NC}"
      return 0
    fi
    
    echo "Attempt $attempt/$max_attempts..."
    sleep 2
    attempt=$((attempt + 1))
  done
  
  echo -e "${RED}❌ Service did not start in time${NC}"
  return 1
}

# Check if service is accessible
if ! wait_for_service "$BASE_URL"; then
  echo -e "${YELLOW}⚠️  Service not accessible. Make sure it's running:${NC}"
  case $TECH_STACK in
    node)
      echo "  Node.js: npm run start or npm run dev"
      ;;
    python)
      echo "  Python:  uvicorn app.main:app or python -m app.main"
      ;;
    java)
      echo "  Java:    mvn spring-boot:run or ./mvnw spring-boot:run"
      ;;
  esac
  exit 1
fi

echo ""

# Run contract tests based on tech stack
case $TECH_STACK in
  node)
    echo -e "${BLUE}🔄 Running Dredd contract tests (Node.js)...${NC}"
    
    if ! command_exists dredd; then
      echo -e "${YELLOW}📦 Installing Dredd...${NC}"
      npm install -g dredd
    fi
    
    # Create dredd.yml if it doesn't exist
    if [ ! -f "dredd.yml" ]; then
      cat > dredd.yml << EOF
dry-run: false
hookfiles: null
language: nodejs
sandbox: false
server: null
server-wait: 3
init: false
custom: {}
names: false
only: []
reporter: []
output: []
header: []
sorted: false
user: null
inline-errors: false
details: false
method: []
color: true
level: info
timestamp: false
silent: false
path: []
hooks-worker-timeout: 5000
hooks-worker-connect-timeout: 1500
hooks-worker-connect-retry: 500
hooks-worker-after-connect-wait: 100
hooks-worker-term-timeout: 5000
hooks-worker-term-retry: 500
hooks-worker-handler-host: 127.0.0.1
hooks-worker-handler-port: 61321
config: ./dredd.yml
blueprint: $SPEC_FILE
endpoint: $BASE_URL
EOF
    fi
    
    if dredd "$SPEC_FILE" "$BASE_URL" --color; then
      echo -e "${GREEN}✅ Contract tests passed!${NC}"
      exit 0
    else
      echo -e "${RED}❌ Contract tests failed${NC}"
      exit 1
    fi
    ;;
    
  python)
    echo -e "${BLUE}🔄 Running Schemathesis contract tests (Python)...${NC}"
    
    if ! command_exists schemathesis; then
      echo -e "${YELLOW}📦 Installing Schemathesis...${NC}"
      pip install schemathesis
    fi
    
    if schemathesis run "$SPEC_FILE" --base-url "$BASE_URL" --checks all --workers auto; then
      echo -e "${GREEN}✅ Contract tests passed!${NC}"
      exit 0
    else
      echo -e "${RED}❌ Contract tests failed${NC}"
      exit 1
    fi
    ;;
    
  java)
    echo -e "${BLUE}🔄 Running Pact contract tests (Java)...${NC}"
    
    if [ -f "pom.xml" ]; then
      # Maven
      if ./mvnw test -Dtest=*ContractTest* -Dpact.provider.url="$BASE_URL"; then
        echo -e "${GREEN}✅ Contract tests passed!${NC}"
        exit 0
      else
        echo -e "${RED}❌ Contract tests failed${NC}"
        exit 1
      fi
    elif [ -f "build.gradle" ]; then
      # Gradle
      if ./gradlew test --tests '*ContractTest*' -Dpact.provider.url="$BASE_URL"; then
        echo -e "${GREEN}✅ Contract tests passed!${NC}"
        exit 0
      else
        echo -e "${RED}❌ Contract tests failed${NC}"
        exit 1
      fi
    else
      echo -e "${RED}❌ No Maven or Gradle build file found${NC}"
      exit 1
    fi
    ;;
    
  *)
    echo -e "${RED}❌ Unknown tech stack: $TECH_STACK${NC}"
    echo "Supported values: node, python, java"
    exit 1
    ;;
esac
