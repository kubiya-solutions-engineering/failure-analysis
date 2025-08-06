#!/usr/bin/env python3
"""
Teams Workflow Summary Script for ADO Build Failure Analysis

Sends detailed failure analysis to Microsoft Teams with PR correlation,
error analysis, and code excerpts following the webhook_prompt.txt specification.
"""

import json
import requests
import sys
import os
import argparse
from datetime import datetime
from typing import Optional

# Import the teams channel mapping
sys.path.append('/tmp')
from teams_channel_mapping import PIPELINE_WEBHOOK_MAPPING


def get_webhook_url_for_pipeline(team_path: str) -> Optional[str]:
    """Get Teams webhook URL for a given pipeline team path."""
    # Direct lookup first
    if team_path in PIPELINE_WEBHOOK_MAPPING:
        return PIPELINE_WEBHOOK_MAPPING[team_path]
    
    # If not found, try partial matches for hierarchical lookup
    for pipeline_key in PIPELINE_WEBHOOK_MAPPING:
        if team_path.startswith(pipeline_key):
            return PIPELINE_WEBHOOK_MAPPING[pipeline_key]
    
    # Fallback to a default channel if available
    default_keys = [key for key in PIPELINE_WEBHOOK_MAPPING.keys() if "Corporate" in key]
    if default_keys:
        return PIPELINE_WEBHOOK_MAPPING[default_keys[0]]
    
    return None


def truncate_text(text: str, max_chars: int = 300) -> str:
    """Truncate text to manageable size."""
    if len(text) <= max_chars:
        return text
    return text[:max_chars - 3] + "..."


def extract_pr_number(pr_url: str) -> str:
    """Extract PR number from GitHub URL."""
    if "github.com" in pr_url and "/pull/" in pr_url:
        try:
            pr_num = pr_url.split("/pull/")[1].split("/")[0].split("?")[0]
            return f"#{pr_num}"
        except (IndexError, ValueError):
            pass
    return ""


def is_github_pr_url(url: str) -> bool:
    """Check if URL is a GitHub PR URL."""
    return "github.com" in url and "/pull/" in url


def format_timestamp(timestamp: Optional[str]) -> str:
    """Format timestamp to human-readable format."""
    if not timestamp or timestamp == "<no value>":
        return datetime.utcnow().strftime("%Y-%m-%d %H:%M:%S UTC")
    
    try:
        # Try parsing ISO format
        if "T" in timestamp:
            dt = datetime.fromisoformat(timestamp.replace("Z", "+00:00"))
            return dt.strftime("%Y-%m-%d %H:%M:%S UTC")
    except ValueError:
        pass
    
    return timestamp


def create_teams_message(args) -> dict:
    """Create Teams MessageCard format message."""
    pr_number = extract_pr_number(args.pr_url)
    is_pr = is_github_pr_url(args.pr_url)
    
    # Format title with PR number if it's a GitHub PR
    title_prefix = f"{pr_number} " if pr_number else ""
    title = f"🚨 Build Failure - {title_prefix}{args.pr_title}"
    
    # Determine button text based on URL type
    button_text = "View PR" if is_pr else "View Build"
    
    # Format timestamp
    formatted_time = format_timestamp(args.triggered_on)
    
    # Build the facts array
    facts = [
        {"name": "Author", "value": args.author},
        {"name": "Branch", "value": args.branch},
        {"name": "What Failed", "value": truncate_text(args.what_failed, 150)},
        {"name": "Time", "value": formatted_time}
    ]
    
    # Add error details if provided
    if args.error_details and args.error_details != "<no value>":
        facts.append({"name": "Error Details", "value": truncate_text(args.error_details, 200)})
    
    # Build sections array
    sections = [
        {
            "activityTitle": title,
            "activitySubtitle": f"Pipeline failure analysis for {args.team_path}",
            "facts": facts,
            "markdown": True
        }
    ]
    
    # Add failure analysis section
    sections.append({
        "activityTitle": "🔍 Failure Analysis",
        "text": f"**Why it failed:** {args.why_failed}\\n\\n**Suggested Fix:** {args.quick_fix_summary}",
        "markdown": True
    })
    
    # Add code excerpt section if provided
    if args.code_excerpt and args.code_excerpt.strip() and args.code_excerpt != "<no value>":
        code_text = args.code_excerpt.replace("\\n", "\\n\\n")
        sections.append({
            "activityTitle": "💻 Code Excerpt",
            "text": f"```\\n{code_text}\\n```",
            "markdown": True
        })
    
    # Build potential actions
    potential_actions = [
        {
            "@type": "OpenUri",
            "name": button_text,
            "targets": [
                {"os": "default", "uri": args.pr_url}
            ]
        }
    ]
    
    # Add logs link if provided
    if args.stack_trace_url and args.stack_trace_url != "<no value>":
        potential_actions.append({
            "@type": "OpenUri",
            "name": "View Logs",
            "targets": [
                {"os": "default", "uri": args.stack_trace_url}
            ]
        })
    
    # Build the complete message
    message = {
        "@type": "MessageCard",
        "@context": "https://schema.org/extensions",
        "summary": f"Build Failure: {args.pr_title}",
        "themeColor": "d63333",  # Red for failures
        "sections": sections,
        "potentialAction": potential_actions
    }
    
    return message


def send_to_teams(webhook_url: str, message: dict) -> bool:
    """Send message to Teams webhook."""
    try:
        headers = {"Content-Type": "application/json"}
        response = requests.post(webhook_url, json=message, headers=headers, timeout=10)
        response.raise_for_status()
        
        if response.status_code == 200:
            print(f"✅ Message sent successfully to Teams")
            return True
        else:
            print(f"❌ Failed to send message. Status code: {response.status_code}")
            print(f"Response: {response.text}")
            return False
            
    except requests.exceptions.RequestException as e:
        print(f"❌ Error sending message to Teams: {e}")
        return False


def main():
    parser = argparse.ArgumentParser(description="Send ADO failure analysis to Teams")
    parser.add_argument("--team-path", required=True, help="Team path from pipeline")
    parser.add_argument("--pr-title", required=True, help="PR title or build name")
    parser.add_argument("--pr-url", required=True, help="GitHub PR or ADO build URL")
    parser.add_argument("--author", required=True, help="Author or triggerer")
    parser.add_argument("--branch", required=True, help="Source branch")
    parser.add_argument("--what-failed", required=True, help="What failed")
    parser.add_argument("--why-failed", required=True, help="Why it failed")
    parser.add_argument("--quick-fix-summary", required=True, help="Suggested fix")
    parser.add_argument("--error-details", help="Additional error details")
    parser.add_argument("--stack-trace-url", help="URL to logs")
    parser.add_argument("--triggered-on", help="Timestamp")
    parser.add_argument("--code-excerpt", help="Code snippet with context")
    
    args = parser.parse_args()
    
    print(f"🔍 Looking up webhook URL for team path: {args.team_path}")
    
    # Get webhook URL for the team path
    webhook_url = get_webhook_url_for_pipeline(args.team_path)
    
    if not webhook_url:
        print(f"❌ No webhook URL found for team path: {args.team_path}")
        print("Available team paths:")
        for path in sorted(PIPELINE_WEBHOOK_MAPPING.keys()):
            print(f"  - {path}")
        sys.exit(1)
    
    print(f"📡 Found webhook URL for team path: {args.team_path}")
    
    # Create and send the message
    message = create_teams_message(args)
    
    # Debug output
    print("📋 Generated message:")
    print(json.dumps(message, indent=2))
    
    success = send_to_teams(webhook_url, message)
    
    if success:
        print("🎉 Build failure analysis sent to Teams successfully!")
        sys.exit(0)
    else:
        print("💥 Failed to send build failure analysis to Teams")
        sys.exit(1)


if __name__ == "__main__":
    main()