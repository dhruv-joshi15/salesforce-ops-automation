# Salesforce Lead Distribution and Automation System

**Author:** Dhruv Joshi  
**Tech Stack:** Salesforce, Apex, Flow Builder, SOQL, Salesforce CLI, VS Code  
**Demo Video:** [Loom Walkthrough](https://www.loom.com/share/b47ab69a8d48451caa546d1dc75956bc)

---

## Overview

This project demonstrates a complete Salesforce automation system designed to streamline sales operations and data management.

The system:
- Imports facility and contact data into Salesforce using Apex and Screen Flows.  
- Aggregates PBJ (Payroll-Based Journal) data to compute quarterly performance metrics.  
- Calculates a weighted **Lead Score** for each Account.  
- Automatically assigns and reassigns Accounts to sales representatives based on territory and lead score.  

This project was developed to showcase end-to-end CRM workflow automation within Salesforce using both **declarative tools (Flows)** and **programmatic logic (Apex)**.

---

## Features

1. **Automated Data Imports**
   - Apex classes for importing Account and Contact data from CSV datasets.
   - Deduplication using a unique Facility ID field.

2. **Lead Scoring Engine**
   - Aggregates PBJ hours across four quarters.
   - Applies weighted logic for chain size and turnover metrics.
   - Updates the Lead Score field for each Account.

3. **Account Assignment Automation**
   - Record-Triggered Flow automatically reassigns disqualified accounts to the next best lead within the same territory.
   - Dynamic territory mapping for reps (e.g., CA, IL, PA).

4. **Scalable Design**
   - Modular Apex classes.
   - Configurable flows that can integrate with real CRM data pipelines.

---

## Architecture

### Apex Classes

| Class | Description |
|--------|-------------|
| `AccountDataImporter` | Handles import and upsert of Account data. |
| `ContactDataImporter` | Creates or updates Administrator contacts and marks inactive ones as replaced. |
| `PBJDataImporter` | Aggregates PBJ contractor hours and stores them by quarter. |
| `LeadScoreService` | Calculates Lead Score based on PBJ data, chain size, and turnover. |

**Location:** `force-app/main/default/classes/`

---

### Salesforce Flows

| Flow | Type | Description |
|------|------|-------------|
| **Run Accounts Import** | Screen Flow | Imports and upserts Accounts via `AccountDataImporter`. |
| **Run Contacts Import** | Screen Flow | Imports Administrator contacts and links them to Accounts. |
| **Run PBJ Import and Score** | Screen Flow | Runs `Run_PBJ_Import_And_Score` Apex action to calculate Lead Scores. |
| **Reassign Disqualified Accounts** | Record-Triggered Flow | Reassigns disqualified Accounts to the next top-scoring Account within the same territory. |

---

### Custom Fields on Account

| Field | Description |
|--------|-------------|
| `CMS_Facility_ID__c` | Unique facility identifier for deduplication. |
| `Lead_Score__c` | Calculated numeric score. |
| `PBJ_Q1_Hours__c` to `PBJ_Q4_Hours__c` | Quarterly contractor hours. |
| `Territory__c` | State/territory for sales rep assignment. |

---

## Lead Scoring Logic

**Lead Score = (Average PBJ Hours) + Chain Size Points + Turnover Points**

| Factor | Rule | Points |
|---------|------|--------|
| Average PBJ Hours | 1 point per hour | Variable |
| Chain Size | 0–5 → 100, 5–25 → 200, 25–50 → 500, 50–100 → 1000, >100 → 2000 | Fixed |
| Turnover % | <30 → 0, 30–40 → 100, 40–50 → 500, 50–60 → 1000, ≥60 → 2000 | Fixed |

---

## Folder Structure

salesforce-lead-distribution-system/
├── force-app/
│ ├── main/
│ │ ├── default/
│ │ │ ├── classes/
│ │ │ │ ├── AccountDataImporter.cls
│ │ │ │ ├── ContactDataImporter.cls
│ │ │ │ ├── PBJDataImporter.cls
│ │ │ │ └── LeadScoreService.cls
│ │ │ ├── flows/
│ │ │ │ ├── Run_Accounts_Import.flow
│ │ │ │ ├── Run_Contacts_Import.flow
│ │ │ │ ├── Run_PBJ_Import_And_Score.flow
│ │ │ │ └── Reassign_Disqualified_Accounts.flow
│ │ │ └── objects/
│ │ │ └── Account/
│ │ │ └── fields/
└── README.md


---

## Demonstration Flow

1. Run import flows (Accounts, Contacts, PBJ) through the Salesforce UI.  
2. Open a sample Account record ("Test Home – CA") to view imported fields and Lead Score.  
3. Demonstrate automatic reassignment logic for disqualified accounts.  
4. Review the Apex code implementation for import and scoring.  

---

## Limitations

- Developer Edition license allows a limited number of users; only three sales reps were created.  
- The Lead Score in the demo is manually set to 82 for visual demonstration.  
- In a production environment, the PBJ Import flow automatically updates this field.

---

## Tech Stack

- Salesforce Developer Edition  
- Apex  
- Flow Builder  
- SOQL  
- Salesforce CLI  
- Visual Studio Code  

---

## Author

**Dhruv Joshi**  
Salesforce Developer and Data Engineer  
GitHub: [dhruv-joshi15](https://github.com/dhruv-joshi15)  
LinkedIn: [Dhruv Joshi](https://www.linkedin.com/in/dhruv-joshi15)
