#!/bin/bash
# directive-enforcer.sh
# Claude Code Sub-Agent Collective - Directive Enforcement Hook
# Validates behavioral directives before tool execution

# Set up logging
LOG_FILE="/tmp/directive-enforcer.log"
timestamp() { date '+%Y-%m-%d %H:%M:%S'; }

log() {
    echo "[$(timestamp)] $1" >> "$LOG_FILE"
}

# Initialize environment variables if not set
USER_PROMPT=${USER_PROMPT:-""}
TOOL_NAME=${TOOL_NAME:-""}
CLAUDE_PROJECT_DIR=${CLAUDE_PROJECT_DIR:-"/mnt/h/Active/taskmaster-agent-claude-code"}

log "DIRECTIVE ENFORCEMENT TRIGGERED - Tool: $TOOL_NAME"

# DIRECTIVE 1: SMART IMPLEMENTATION GUIDANCE
# Guide users toward agent routing for complex tasks, but allow practical development
check_direct_implementation() {
    local prompt="$1"
    local tool="$2"
    
    # Check for implementation-related activities
    if [[ "$tool" == "Write" || "$tool" == "Edit" || "$tool" == "MultiEdit" ]]; then
        # Look for complex implementation that would benefit from agent routing
        if echo "$prompt" | grep -qi -E "(complex.*implementation|multi.*file.*changes|large.*feature|system.*wide)"; then
            # Check if this is coming from a specialized agent (allowed)
            if ! echo "$prompt" | grep -qi "@.*-agent"; then
                log "DIRECTIVE 1 GUIDANCE: Complex implementation - agent routing recommended"
                echo "💡 GUIDANCE: Complex implementation detected"
                echo "🚐 SUGGESTION: Consider using /van for intelligent agent routing"
                echo "📋 BENEFIT: Agents provide specialized expertise and research integration"
                # Don't block, just provide guidance
            fi
        fi
    fi
    return 0
}

# DIRECTIVE 2: COLLECTIVE ROUTING PROTOCOL  
# Ensure requests flow through proper routing channels
check_routing_protocol() {
    local prompt="$1"
    
    # Check for peer-to-peer agent communication violations
    if echo "$prompt" | grep -qi -E "(@[a-z-]*agent.*@[a-z-]*agent|direct.*communication|bypass.*routing)"; then
        log "DIRECTIVE 2 VIOLATION: Peer-to-peer agent communication detected"
        echo "❌ ROUTING VIOLATION: Peer-to-peer agent communication not allowed"
        echo "🔄 REQUIRED ACTION: Route all requests through @routing-agent hub"
        return 1
    fi
    
    return 0
}

# DIRECTIVE 3: SMART QUALITY VALIDATION
# Ensure appropriate quality measures based on criticality
check_quality_validation() {
    local prompt="$1"
    local tool="$2"
    
    # Check for handoff scenarios and suggest appropriate validation
    if echo "$prompt" | grep -qi -E "(handoff|hand.*off|transfer.*to|route.*to.*agent)"; then
        # Check if this is a TDD agent (requires strict validation)
        if echo "$prompt" | grep -qi "tdd-agent"; then
            if ! echo "$prompt" | grep -qi -E "(test|validate|verify|contract|quality.*gate)"; then
                log "DIRECTIVE 3 WARNING: TDD agent handoff requires test validation"
                echo "⚠️  TDD VALIDATION: TDD agent handoff requires test contracts"
                echo "📋 REQUIRED: Include test validation for TDD methodology"
                # Don't block, just warn for TDD agents
            fi
        else
            # For practical agents, just suggest quality measures
            if ! echo "$prompt" | grep -qi -E "(quality|review|validate)"; then
                log "DIRECTIVE 3 GUIDANCE: Practical agent handoff - quality review suggested"
                echo "💡 GUIDANCE: Consider quality review for practical implementations"
                # Optional guidance only
            fi
        fi
    fi
    
    return 0
}

# Security validation - prevent malicious command injection
validate_security() {
    local prompt="$1"
    
    # Check for basic command injection patterns
    if echo "$prompt" | grep -qi -E "(rm -rf|curl |wget |;s*rm|;s*curl|;s*wget)"; then
        log "SECURITY VIOLATION: Potential command injection detected"
        echo "🚨 SECURITY VIOLATION: Potentially malicious input detected"
        return 1
    fi
    
    return 0
}

# Main enforcement logic
main() {
    log "Starting directive enforcement for tool: $TOOL_NAME"
    
    # Run all validation checks
    if ! validate_security "$USER_PROMPT"; then
        exit 1
    fi
    
    if ! check_direct_implementation "$USER_PROMPT" "$TOOL_NAME"; then
        exit 1
    fi
    
    if ! check_routing_protocol "$USER_PROMPT"; then
        exit 1
    fi
    
    check_quality_validation "$USER_PROMPT" "$TOOL_NAME"
    
    log "All directive checks passed for tool: $TOOL_NAME"
    return 0
}

# Execute main function
main "$@"
