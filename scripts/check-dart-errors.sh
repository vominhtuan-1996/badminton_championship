#!/bin/bash

# Script: check-dart-errors.sh
# Purpose: Run dart analyze across all Dart/Flutter packages in the project
# Usage: ./scripts/check-dart-errors.sh

set -e

echo "🔍 Checking Dart errors across project..."
echo "============================================"

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

ERROR_COUNT=0

# Function to check a directory
check_package() {
  local package_path=$1
  local package_name=$(basename "$package_path")

  if [ ! -f "$package_path/pubspec.yaml" ]; then
    return 0
  fi

  echo ""
  echo -e "${YELLOW}📦 Checking: $package_name ($package_path)${NC}"

  cd "$package_path"

  # Determine if this is a Flutter or Dart package
  if grep -q "^flutter:" pubspec.yaml 2>/dev/null; then
    # Flutter package - can use --no-fatal-infos
    if ! flutter analyze --no-fatal-infos; then
      echo -e "${RED}❌ Flutter analyze found issues in $package_name${NC}"
      ((ERROR_COUNT++))
    else
      echo -e "${GREEN}✅ No issues in $package_name${NC}"
    fi
  else
    # Pure Dart package - dart analyze doesn't have --no-fatal-infos flag
    if ! dart analyze; then
      echo -e "${RED}❌ Dart analyze found issues in $package_name${NC}"
      ((ERROR_COUNT++))
    else
      echo -e "${GREEN}✅ No issues in $package_name${NC}"
    fi
  fi

  cd - > /dev/null
}

# Get project root
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_ROOT"

# Check mobile app
check_package "clients/mobile_app"

# Check backend
check_package "backend"

# Check packages
check_package "packages/shared_models"
check_package "packages/shared_core"

echo ""
echo "============================================"

if [ $ERROR_COUNT -eq 0 ]; then
  echo -e "${GREEN}✅ All packages passed Dart analysis!${NC}"
  exit 0
else
  echo -e "${RED}❌ Found $ERROR_COUNT package(s) with analysis issues${NC}"
  echo -e "${YELLOW}Please fix the errors above before committing.${NC}"
  exit 1
fi
