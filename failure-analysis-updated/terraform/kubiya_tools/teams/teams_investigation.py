#!/usr/bin/env python3
"""
Teams Investigation Script

Sends a simple notification that an ADO build failure is under investigation.
Adapted from the original kubiya-comm-tools teams_investigation.py.
"""

import json
import requests
import sys
import os
import argparse

# Import the teams channel mapping
sys.path.append('/tmp')
from teams_channel_mapping import PIPELINE_WEBHOOK_MAPPING


def get_webhook_url_for_pipeline(team_path: str) -> str:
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
    
    raise ValueError(f"No Teams webhook configured for pipeline: {team_path}")


def is_github_pr_url(url: str) -> bool:
    """Check if URL is a valid GitHub PR URL."""
    return "github.com" in url and "/pull/" in url


def create_investigation_payload(pr_title: str, pr_url: str) -> dict:
    """Create the Teams MessageCard payload for investigation notification."""
    
    payload = {
        "@type": "MessageCard",
        "@context": "http://schema.org/extensions",
        "themeColor": "0078D4",  # Blue for "in progress"
        "summary": "ADO Build Failure Investigation",
        "sections": [{
            "activityTitle": "📥 Incoming ADO Build Failure Detected",
            "activitySubtitle": "We're analyzing the failed Azure DevOps pipeline",
            "facts": [
                {
                    "name": "Build/PR Title",
                    "value": pr_title
                },
                {
                    "name": "Status", 
                    "value": "⏳ Investigating root cause..."
                }
            ],
            "markdown": True
        }],
        "potentialAction": [{
            "@type": "OpenUri",
            "name": "View PR" if is_github_pr_url(pr_url) else "View Build",
            "targets": [{
                "os": "default",
                "uri": pr_url
            }]
        }]
    }
    
    return payload


def send_teams_notification(webhook_url: str, payload: dict) -> bool:
    """Send the payload to Teams webhook and return success status."""
    
    print("=== SENDING INVESTIGATION NOTICE TO TEAMS ===")
    print(f"Webhook URL: {webhook_url}")
    print("Sending investigation notification...")
    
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
            print("✅ Teams investigation notice sent successfully!")
            return True
        else:
            print(f"❌ Teams notification failed with HTTP status: {response.status_code}")
            return False
            
    except requests.exceptions.RequestException as e:
        print(f"❌ Error sending Teams notification: {e}")
        return False


def main():
    """Main function to handle command line arguments and send notification."""
    
    parser = argparse.ArgumentParser(description="Send Teams investigation notification for ADO build failure")
    parser.add_argument("--team-path", required=True, help="Pipeline path from resource.definition.path (used to determine team)")
    parser.add_argument("--pr-title", required=True, help="PR title or build name")
    parser.add_argument("--pr-url", required=True, help="PR URL or build URL")
    parser.add_argument("--debug", action="store_true", help="Enable debug output")
    
    args = parser.parse_args()
    
    # Get webhook URL based on team path
    try:
        webhook_url = get_webhook_url_for_pipeline(args.team_path)
    except ValueError as e:
        print(f"❌ {e}")
        print("Available team paths:")
        for path in sorted(PIPELINE_WEBHOOK_MAPPING.keys()):
            print(f"  - {path}")
        sys.exit(1)
    
    # Debug output
    if args.debug:
        print("=== DEBUGGING TEAMS INVESTIGATION ===")
        print(f"TEAM_PATH: {args.team_path}")
        print(f"WEBHOOK_URL: {webhook_url}")
        print(f"PR_TITLE: {args.pr_title}")
        print(f"PR_URL: {args.pr_url}")
        print("=====================================")
        print("")
    
    # Create payload
    payload = create_investigation_payload(
        pr_title=args.pr_title,
        pr_url=args.pr_url
    )
    
    # Debug: Show final payload
    if args.debug:
        print("=== FINAL JSON PAYLOAD ===")
        print(json.dumps(payload, indent=2))
        print("==========================")
        print("")
    
    # Send notification
    success = send_teams_notification(webhook_url, payload)
    
    # Exit with appropriate code
    sys.exit(0 if success else 1)


if __name__ == "__main__":
    main()