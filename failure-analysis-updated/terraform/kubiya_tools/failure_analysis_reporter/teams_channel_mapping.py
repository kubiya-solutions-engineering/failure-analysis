"""
Teams Channel Mapping Configuration for ADO Build Failure Analysis

Maps ADO pipeline team paths to their corresponding Teams webhook URLs for 
failure analysis notifications.
"""

# Pipeline team path to Teams webhook URL mapping
PIPELINE_WEBHOOK_MAPPING = {
    # GBST Programming Team
    "\\GBST (New)\\Programming": "https://aenetworks365.webhook.office.com/webhookb2/06363784-a02d-47a3-b539-16796657fe54@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/dd78dea682594e31babbe7008179191a/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V2WwtUGr8Y_i9cP8znjpvDDTj6QSsMkPDQlyDCzKamwsI1",
    
    # SMRS Ad Sales Team  
    "\\SMRS (NEW)\\AdSales": "https://aenetworks365.webhook.office.com/webhookb2/06363784-a02d-47a3-b539-16796657fe54@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/31cf67debf554b49979cdb73c265cb1d/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V2Y5rV4DeqCOKnajPUwud82klGBL60U0FlC8hR-K3hAUg1",

    # GBST Corporate Team
    "\\GBST (New)\\Corporate": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",
    
    # DevOps Platform Teams
    "\\GBST (New)\\Infra": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",
    
    "DevOps (NEW)": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",
    
    # SMRS Teams
    "\\SMRS (NEW)\\Cluster": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",
    
    "\\SMRS (NEW)\\Distribution": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",
    
    "\\SMRS (NEW)\\Marketing": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",
    
    # Quality Engineering
    "QA": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",
    
    # DMG Teams
    "\\DMG (NEW)\\Infra-EKS": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",
    
    "\\DMG (NEW)\\Data": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",
    
    # Enterprise Services
    "EMS (NEW)": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",
    
    # Training and Tech Lab
    "Training": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",
    
    "Techlab": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",
}

# Default webhook URL for unmapped pipelines
DEFAULT_WEBHOOK_URL = "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1"


def get_webhook_url_for_pipeline(pipeline_path: str) -> str:
    """
    Get the Teams webhook URL for a given pipeline path.
    
    Args:
        pipeline_path: ADO pipeline path (team-level path from extract-team-path)
        
    Returns:
        Teams webhook URL for the pipeline
        
    Raises:
        ValueError: If no webhook is configured and no default is set
    """
    # Clean up the pipeline path
    pipeline_path = pipeline_path.strip()
    
    print(f"🔍 Looking up Teams webhook for pipeline path: '{pipeline_path}'")
    
    # Try exact match first
    webhook_url = PIPELINE_WEBHOOK_MAPPING.get(pipeline_path)
    
    if webhook_url:
        print(f"✅ Exact match found for pipeline '{pipeline_path}'")
        return webhook_url
    
    # Try partial matches (case-insensitive) - especially useful for hierarchical paths
    pipeline_lower = pipeline_path.lower()
    for mapped_pipeline, url in PIPELINE_WEBHOOK_MAPPING.items():
        if url is None:  # Skip disabled mappings
            continue
            
        mapped_lower = mapped_pipeline.lower()
        
        # Check if pipeline path starts with the mapped pattern (hierarchical matching)
        if pipeline_lower.startswith(mapped_lower) or mapped_lower in pipeline_lower:
            print(f"✅ Partial match found: '{pipeline_path}' matched to '{mapped_pipeline}'")
            return url
    
    # Return default if no match found
    if DEFAULT_WEBHOOK_URL:
        print(f"⚠️ No specific mapping found for pipeline '{pipeline_path}', using default webhook")
        return DEFAULT_WEBHOOK_URL
    else:
        print(f"❌ No webhook configured for pipeline '{pipeline_path}' and no default webhook set")
        raise ValueError(f"No Teams webhook configured for pipeline: {pipeline_path}")


def list_configured_teams() -> dict:
    """
    Get a summary of all configured team mappings.
    
    Returns:
        Dictionary mapping team paths to webhook status
    """
    return {
        path: "configured" if url else "disabled" 
        for path, url in PIPELINE_WEBHOOK_MAPPING.items()
    }


def validate_webhook_mapping() -> list:
    """
    Validate all webhook URLs in the mapping.
    
    Returns:
        List of validation errors (empty if all valid)
    """
    errors = []
    
    for path, url in PIPELINE_WEBHOOK_MAPPING.items():
        if url and not url.startswith('https://'):
            errors.append(f"Invalid URL for path '{path}': {url}")
        elif url and 'webhook.office.com' not in url:
            errors.append(f"Non-Teams webhook URL for path '{path}': {url}")
    
    if DEFAULT_WEBHOOK_URL and not DEFAULT_WEBHOOK_URL.startswith('https://'):
        errors.append(f"Invalid default webhook URL: {DEFAULT_WEBHOOK_URL}")
    
    return errors


# Validate configuration on import
_validation_errors = validate_webhook_mapping()
if _validation_errors:
    print("⚠️ Teams webhook mapping validation errors:")
    for error in _validation_errors:
        print(f"  - {error}")
else:
    print(f"✅ Teams webhook mapping validated: {len(PIPELINE_WEBHOOK_MAPPING)} team mappings configured")