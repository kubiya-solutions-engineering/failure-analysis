#!/usr/bin/env python3
"""
Teams Failure Analysis Summary Script

Sends comprehensive ADO build failure analysis to Microsoft Teams with 
PR details, failure information, code context, and action buttons.
"""

import json
import requests
import sys
import os
from datetime import datetime
from typing import Optional

# Import the teams channel mapping
sys.path.append('/tmp')
from teams_channel_mapping import get_webhook_url_for_pipeline


def truncate_text(text: str, max_lines: int = 4, max_chars: int = 400) -> str:
    """Truncate text to manageable size for Teams display."""
    if not text:
        return "Not available"
    
    lines = text.split('\n')[:max_lines]
    truncated = '\n'.join(lines)
    
    if len(truncated) > max_chars:
        truncated = truncated[:max_chars] + "..."
    
    return truncated


def extract_build_number(pipeline_name: str, commit_sha: str = None) -> str:
    """Extract build identifier for display."""
    if commit_sha:
        return f"{pipeline_name[:20]}... ({commit_sha[:7]})"
    return pipeline_name


def is_github_url(url: str) -> bool:
    """Check if URL is a GitHub URL."""
    return url and "github.com" in url and ("/pull/" in url or "/commit/" in url)


def format_timestamp(timestamp: Optional[str]) -> str:
    """Format ISO timestamp to human-readable format."""
    if not timestamp or timestamp == "<no value>":
        timestamp = datetime.utcnow().isoformat() + "Z"
    
    try:
        # Parse ISO format
        dt = datetime.fromisoformat(timestamp.replace('Z', '+00:00'))
        return dt.strftime("%b %d, %Y at %I:%M %p UTC")
    except (ValueError, AttributeError):
        return timestamp or "Unknown time"


def create_teams_payload(
    pipeline_name: str,
    commit_sha: str,
    branch: str,
    triggered_by: str,
    failure_time: str,
    failure_reason: str,
    pr_url: str,
    pr_title: str,
    pr_author: str,
    what_failed: str,
    why_failed: str,
    quick_fix_summary: str,
    error_details: str,
    stack_trace_url: str,
    code_excerpt: str = None,
    region: str = None
) -> dict:
    """Create the Teams MessageCard payload for failure analysis."""
    
    # Process and format data
    build_display = extract_build_number(pipeline_name, commit_sha)
    formatted_time = format_timestamp(failure_time)
    truncated_error = truncate_text(error_details)
    truncated_failure_reason = truncate_text(failure_reason, max_lines=2, max_chars=200)
    
    # Determine title and URLs
    if pr_title and pr_title != "<no value>":
        title = f"🚨 Build Failure: {pr_title}"
    else:
        title = f"🚨 Build Failure: {build_display}"
    
    # Build facts array
    facts = [
        {
            "name": "🏗️ Pipeline",
            "value": pipeline_name
        },
        {
            "name": "👤 Triggered By", 
            "value": triggered_by or "Unknown"
        },
        {
            "name": "📂 Branch",
            "value": branch or "Unknown"
        }
    ]
    
    if commit_sha and commit_sha != "<no value>":
        facts.append({
            "name": "📝 Commit",
            "value": commit_sha[:12] if len(commit_sha) > 12 else commit_sha
        })
    
    if pr_author and pr_author != "<no value>":
        facts.append({
            "name": "✍️ PR Author",
            "value": pr_author
        })
    
    facts.extend([
        {
            "name": "❌ What Failed",
            "value": truncate_text(what_failed, max_lines=2, max_chars=150)
        },
        {
            "name": "🔍 Why It Failed", 
            "value": truncate_text(why_failed, max_lines=3, max_chars=200)
        },
        {
            "name": "🔧 How to Fix",
            "value": truncate_text(quick_fix_summary, max_lines=3, max_chars=200)
        },
        {
            "name": "📋 Error Details",
            "value": truncated_error
        }
    ])
    
    # Add code excerpt if provided and not empty
    if code_excerpt and code_excerpt.strip() and code_excerpt != "<no value>":
        facts.append({
            "name": "💻 Code Context",
            "value": f"```\n{truncate_text(code_excerpt, max_lines=6, max_chars=300)}\n```"
        })
    
    # Create action buttons
    actions = []
    
    if pr_url and pr_url != "<no value>":
        button_text = "View PR" if is_github_url(pr_url) else "View Build"
        actions.append({
            "@type": "OpenUri",
            "name": button_text,
            "targets": [{
                "os": "default",
                "uri": pr_url
            }]
        })
    
    if stack_trace_url and stack_trace_url != "<no value>":
        actions.append({
            "@type": "OpenUri", 
            "name": "View Logs",
            "targets": [{
                "os": "default",
                "uri": stack_trace_url
            }]
        })
    
    # Build the complete payload
    payload = {
        "@type": "MessageCard",
        "@context": "http://schema.org/extensions",
        "themeColor": "FF0000",  # Red for failures
        "summary": title,
        "sections": [{
            "activityTitle": title,
            "activitySubtitle": f"Failed on {formatted_time}" + (f" in {region.upper()}" if region else ""),
            "facts": facts,
            "markdown": True
        }]
    }
    
    if actions:
        payload["potentialAction"] = actions
    
    return payload


def send_teams_notification(webhook_url: str, payload: dict) -> bool:
    """Send the payload to Teams webhook and return success status."""
    
    print("=== SENDING FAILURE ANALYSIS TO TEAMS ===")
    print(f"Webhook URL: {webhook_url}")
    print("Sending comprehensive failure analysis...")
    
    try:
        response = requests.post(
            webhook_url,
            json=payload,
            headers={"Content-Type": "application/json"},
            timeout=30
        )
        
        print("")
        print("=== WEBHOOK RESPONSE ===")
        print(f"HTTP Status: {response.status_code}")
        print(f"Response: {response.text}")
        print("========================")
        print("")
        
        if response.status_code == 200:
            print("✅ Teams failure analysis sent successfully!")
            return True
        else:
            print(f"❌ Teams notification failed with HTTP status: {response.status_code}")
            return False
            
    except requests.exceptions.RequestException as e:
        print(f"❌ Error sending Teams notification: {e}")
        return False


def main():
    """Main function to handle environment variables and send notification."""
    
    # Get all environment variables
    team_path = os.getenv('team_path', 'DEFAULT_TEAM')
    pipeline_name = os.getenv('pipeline_name', 'Unknown Pipeline')
    commit_sha = os.getenv('commit_sha', '')
    branch = os.getenv('branch', 'unknown')
    triggered_by = os.getenv('triggered_by', 'Unknown')
    failure_time = os.getenv('failure_time', '')
    failure_reason = os.getenv('failure_reason', 'Build failed')
    pr_url = os.getenv('pr_url', '')
    pr_title = os.getenv('pr_title', '')
    pr_author = os.getenv('pr_author', '')
    what_failed = os.getenv('what_failed', 'Build process failed')
    why_failed = os.getenv('why_failed', 'Root cause analysis in progress')
    quick_fix_summary = os.getenv('quick_fix_summary', 'Check logs for more details')
    error_details = os.getenv('error_details', 'Error details not available')
    stack_trace_url = os.getenv('stack_trace_url', '')
    code_excerpt = os.getenv('code_excerpt', '')
    region = os.getenv('region', '')
    
    print(f"🔄 Processing failure analysis for pipeline: {pipeline_name}")
    print(f"📍 Team path: {team_path}")
    print(f"🌍 Region: {region}")
    
    # Get webhook URL based on team path
    try:
        webhook_url = get_webhook_url_for_pipeline(team_path)
    except ValueError as e:
        print(f"❌ Error getting webhook URL: {e}")
        sys.exit(1)
    
    # Create payload
    payload = create_teams_payload(
        pipeline_name=pipeline_name,
        commit_sha=commit_sha,
        branch=branch,
        triggered_by=triggered_by,
        failure_time=failure_time,
        failure_reason=failure_reason,
        pr_url=pr_url,
        pr_title=pr_title,
        pr_author=pr_author,
        what_failed=what_failed,
        why_failed=why_failed,
        quick_fix_summary=quick_fix_summary,
        error_details=error_details,
        stack_trace_url=stack_trace_url,
        code_excerpt=code_excerpt,
        region=region
    )
    
    # Debug: Show payload structure
    print("=== TEAMS PAYLOAD SUMMARY ===")
    print(f"Title: {payload['summary']}")
    print(f"Facts count: {len(payload['sections'][0]['facts'])}")
    print(f"Actions count: {len(payload.get('potentialAction', []))}")
    print("==============================")
    print("")
    
    # Send notification
    success = send_teams_notification(webhook_url, payload)
    
    # Exit with appropriate code
    sys.exit(0 if success else 1)


if __name__ == "__main__":
    main()