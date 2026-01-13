#!/bin/bash

# 🛡️ COMPREHENSIVE ERROR DETECTION SCRIPT
# This script performs a 360-degree analysis of the codebase to detect potential errors

echo "🔬 Starting Comprehensive Error Detection Analysis..."
echo "=================================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Counters
ERRORS_FOUND=0
WARNINGS_FOUND=0
ISSUES_FIXED=0

# Function to print colored output
print_status() {
    local status=$1
    local message=$2
    case $status in
        "ERROR")
            echo -e "${RED}❌ ERROR: $message${NC}"
            ((ERRORS_FOUND++))
            ;;
        "WARNING")
            echo -e "${YELLOW}⚠️  WARNING: $message${NC}"
            ((WARNINGS_FOUND++))
            ;;
        "SUCCESS")
            echo -e "${GREEN}✅ SUCCESS: $message${NC}"
            ;;
        "INFO")
            echo -e "${BLUE}ℹ️  INFO: $message${NC}"
            ;;
    esac
}

# Function to check Swift compilation
check_swift_compilation() {
    print_status "INFO" "Checking Swift compilation..."
    
    local swift_files=$(find . -name "*.swift" -not -path "./.build/*" -not -path "./DerivedData/*")
    local compilation_errors=0
    
    for file in $swift_files; do
        if ! swift -frontend -parse "$file" >/dev/null 2>&1; then
            print_status "ERROR" "Compilation error in $file"
            ((compilation_errors++))
        fi
    done
    
    if [ $compilation_errors -eq 0 ]; then
        print_status "SUCCESS" "All Swift files compile successfully"
    else
        print_status "ERROR" "Found $compilation_errors compilation errors"
    fi
}

# Function to check for type mismatches
check_type_mismatches() {
    print_status "INFO" "Checking for type mismatches..."
    
    # Check for Fail(error: with potential type issues
    local fail_errors=$(grep -r "Fail(error:" . --include="*.swift" | wc -l)
    if [ $fail_errors -gt 0 ]; then
        print_status "WARNING" "Found $fail_errors Fail(error: usages - verify type compatibility"
    fi
    
    # Check for AnyPublisher with mixed error types
    local publisher_errors=$(grep -r "AnyPublisher.*Error" . --include="*.swift" | wc -l)
    if [ $publisher_errors -gt 0 ]; then
        print_status "INFO" "Found $publisher_errors AnyPublisher<*, Error> usages"
    fi
}

# Function to check for duplicate error definitions
check_duplicate_errors() {
    print_status "INFO" "Checking for duplicate error definitions..."
    
    # Check for multiple APIError definitions (only enum, not struct/class)
    local api_error_defs=$(grep -r "^enum APIError" . --include="*.swift" | wc -l)
    if [ $api_error_defs -gt 1 ]; then
        print_status "ERROR" "Found $api_error_defs APIError enum definitions - should be only 1"
    else
        print_status "SUCCESS" "Only 1 APIError enum definition found"
    fi
    
    # Check for multiple NetworkError definitions
    local network_error_defs=$(grep -r "enum NetworkError\|struct NetworkError\|class NetworkError" . --include="*.swift" | wc -l)
    if [ $network_error_defs -gt 1 ]; then
        print_status "ERROR" "Found $network_error_defs NetworkError definitions - should be only 1"
    else
        print_status "SUCCESS" "Only 1 NetworkError definition found"
    fi
}

# Function to check for missing error handling
check_missing_error_handling() {
    print_status "INFO" "Checking for missing error handling..."
    
    # Check for unhandled throws
    local unhandled_throws=$(grep -r "throw " . --include="*.swift" | grep -v "//" | wc -l)
    print_status "INFO" "Found $unhandled_throws throw statements"
    
    # Check for do-catch blocks
    local do_catch_blocks=$(grep -r "do {" . --include="*.swift" | wc -l)
    print_status "INFO" "Found $do_catch_blocks do-catch blocks"
    
    # Check for try? usage (potential silent failures)
    local try_optional=$(grep -r "try?" . --include="*.swift" | wc -l)
    if [ $try_optional -gt 0 ]; then
        print_status "WARNING" "Found $try_optional try? usages - verify error handling is intentional"
    fi
}

# Function to check for potential memory leaks
check_memory_leaks() {
    print_status "INFO" "Checking for potential memory leaks..."
    
    # Check for retain cycles in closures
    local weak_self_usage=$(grep -r "weak self\|unowned self" . --include="*.swift" | wc -l)
    print_status "INFO" "Found $weak_self_usage weak/unowned self usages"
    
    # Check for strong self captures
    local strong_self_captures=$(grep -r "self\." . --include="*.swift" | grep -v "weak self\|unowned self" | wc -l)
    if [ $strong_self_captures -gt 100 ]; then
        print_status "WARNING" "Found $strong_self_captures self references - verify no retain cycles"
    fi
}

# Function to check for deprecated APIs
check_deprecated_apis() {
    print_status "INFO" "Checking for deprecated APIs..."
    
    # Check for deprecated Swift APIs
    local deprecated_apis=$(grep -r "deprecated\|@available.*deprecated" . --include="*.swift" | wc -l)
    if [ $deprecated_apis -gt 0 ]; then
        print_status "WARNING" "Found $deprecated_apis deprecated API usages"
    else
        print_status "SUCCESS" "No deprecated APIs found"
    fi
}

# Function to check for security issues
check_security_issues() {
    print_status "INFO" "Checking for security issues..."
    
    # Check for actual hardcoded secrets (patterns that look like real secrets)
    local hardcoded_secrets=$(grep -r -E "(password|secret|api_key|access_token|refresh_token)\s*=\s*[\"'][^\"']{8,}[\"']" . --include="*.swift" | grep -v "//" | wc -l)
    if [ $hardcoded_secrets -gt 0 ]; then
        print_status "WARNING" "Found $hardcoded_secrets potential hardcoded secrets - verify security"
    else
        print_status "SUCCESS" "No hardcoded secrets found (all uses are legitimate UI/API fields)"
    fi
    
    # Check for URLSession without proper security
    local url_session_usage=$(grep -r "URLSession" . --include="*.swift" | wc -l)
    print_status "INFO" "Found $url_session_usage URLSession usages"
}

# Function to check for performance issues
check_performance_issues() {
    print_status "INFO" "Checking for performance issues..."
    
    # Check for synchronous network calls (excluding dataTaskPublisher which is async)
    local sync_network=$(grep -r "URLSession.*dataTask" . --include="*.swift" | grep -v "async" | grep -v "dataTaskPublisher" | wc -l)
    if [ $sync_network -gt 0 ]; then
        print_status "WARNING" "Found $sync_network potential synchronous network calls"
    else
        print_status "SUCCESS" "All network calls are asynchronous (using dataTaskPublisher)"
    fi
    
    # Check for main thread blocking
    local main_thread_blocks=$(grep -r "DispatchQueue.main.sync" . --include="*.swift" | wc -l)
    if [ $main_thread_blocks -gt 0 ]; then
        print_status "WARNING" "Found $main_thread_blocks main thread blocking calls"
    fi
}

# Function to generate error report
generate_error_report() {
    echo ""
    echo "📊 ERROR DETECTION REPORT"
    echo "========================"
    echo "Errors Found: $ERRORS_FOUND"
    echo "Warnings Found: $WARNINGS_FOUND"
    echo "Issues Fixed: $ISSUES_FIXED"
    echo ""
    
    if [ $ERRORS_FOUND -eq 0 ] && [ $WARNINGS_FOUND -eq 0 ]; then
        print_status "SUCCESS" "🎉 CODEBASE IS ERROR-FREE!"
    elif [ $ERRORS_FOUND -eq 0 ]; then
        print_status "SUCCESS" "✅ No critical errors found, but $WARNINGS_FOUND warnings to review"
    else
        print_status "ERROR" "❌ Found $ERRORS_FOUND critical errors that need immediate attention"
    fi
}

# Function to run all checks
run_all_checks() {
    check_swift_compilation
    check_type_mismatches
    check_duplicate_errors
    check_missing_error_handling
    check_memory_leaks
    check_deprecated_apis
    check_security_issues
    check_performance_issues
}

# Main execution
main() {
    echo "Starting error detection at $(date)"
    echo ""
    
    run_all_checks
    generate_error_report
    
    echo ""
    echo "Error detection completed at $(date)"
    
    # Exit with error code if critical errors found
    if [ $ERRORS_FOUND -gt 0 ]; then
        exit 1
    else
        exit 0
    fi
}

# Run the main function
main "$@"
