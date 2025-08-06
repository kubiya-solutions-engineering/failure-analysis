"""
Teams Channel Mapping Configuration

Maps pipeline names to their corresponding Teams webhook URLs for investigation notifications.
"""

# Pipeline name to Teams webhook URL mapping
PIPELINE_WEBHOOK_MAPPING = {
    # GBST Programming Team - all pipelines under \GBST (New)\Programming
    "\\GBST (New)\\Programming": "https://aenetworks365.webhook.office.com/webhookb2/06363784-a02d-47a3-b539-16796657fe54@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/dd78dea682594e31babbe7008179191a/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V2WwtUGr8Y_i9cP8znjpvDDTj6QSsMkPDQlyDCzKamwsI1",
    
    # SMRS Ad Sales Team
    "\\SMRS (NEW)\\AdSales": "https://aenetworks365.webhook.office.com/webhookb2/06363784-a02d-47a3-b539-16796657fe54@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/31cf67debf554b49979cdb73c265cb1d/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V2Y5rV4DeqCOKnajPUwud82klGBL60U0FlC8hR-K3hAUg1",

    # GBST Corporate Team TEST - all pipelines under \GBST (New)\Corporate TEST
    "\\GBST (New)\\Corporate": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",
    
    # Pipelines now configured with webhook URLs:
    "AE Common Framework": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",  # Team - DevSecOps Platform
    "Ansible (NEW)": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",  # Team - DevSecOps Platform - Internal  
    "DevOps (NEW)": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",  # Team - DevSecOps Platform - Internal
    "EMS (NEW)": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",  # Team - Enterprise Media Solutions
    "\\GBST (New)\\International": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",  # Team - GCS GPS-GSS
    "\\GBST (New)\\Rights": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",  # Team - Rights
    "\\GBST (New)\\Infra": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",  # Team - DevSecOps Platform - Internal
    "QA": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",  # Team - Quality Engineering
    "\\SMRS (NEW)\\Cluster": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",  # Team - DevSecOps Platform - Internal
    "\\SMRS (NEW)\\Distribution": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",  # Team - Distribution
    "\\SMRS (NEW)\\Marketing": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",  # Team - Ad Sales Linear (unconfigured)
    "\\SMRS (NEW)\\Research": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",  # Team - Research
    "Techlab": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",  # No team specified
    "Training": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",  # Team - DevSecOps Platform - Internal
    "\\DMG (NEW)\\Infra-EKS": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",  # Team - DevSecOps Platform - Internal
    "\\DMG (NEW)\\Integrations": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",  # No team specified
    "\\DMG (NEW)\\Data": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",  # No team specified  
    "\\DMG (NEW)\\Reports": "https://aenetworks365.webhook.office.com/webhookb2/9a0e1af2-9780-41f6-836c-a535e21ca3c3@f7288ab1-d508-47ba-b334-7331cff3374c/IncomingWebhook/0c721d22abfb493eaa6dc9d3a59e7d29/35820cf0-eb87-4946-b5b6-17eaeac11eb3/V228W-OzJaDrurfw_Rx6uAorAA5Vul73a6K5vgMMPDkrM1",  # No team specified
}