# Azure App Creation with M365 — Terraform Module

## Overview

This Terraform configuration creates an **Azure AD Application**, **Client Secret**, **Service Principal**, assigns **RBAC roles across all Azure subscriptions**, and grants **Microsoft 365 / Microsoft Graph API permissions**.

This folder is **fully self-contained** — you only need this folder to run it. No other folders or external module sources are required.

---

## What Gets Created

| Resource | Description |
|----------|-------------|
| `azuread_application` | Azure AD App Registration |
| `azuread_application_password` | Client secret with auto-rotation timer |
| `azuread_service_principal` | Service Principal linked to the app |
| `azurerm_role_assignment` x4 | Roles assigned to SP across **all** subscriptions |
| `azuread_app_role_assignment` x4 | Microsoft Graph API permissions |

### RBAC Roles Assigned (on every subscription)
- ✅ **Reader**
- ✅ **Cost Management Reader**
- ✅ **Advisor Reviews Reader**
- ✅ **Tag Contributor**

### Microsoft Graph Permissions Assigned
- ✅ **Directory.Read.All**
- ✅ **Group.Read.All**
- ✅ **Organization.Read.All**
- ✅ **Reports.Read.All**

---

## Folder Structure

```
azure-app-with-m365/
├── modules/
│   ├── azure_ad_app/              # Creates AD App, Secret, Service Principal
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── azure_role_assignments/    # Assigns RBAC roles across all subscriptions
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── msgraph_permissions/       # Assigns Microsoft Graph API permissions
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
├── main.tf                        # Root config — calls all three modules
├── variables.tf
├── outputs.tf
├── backend.tf
├── terraform.tfvars
└── README.md
```

---

## Prerequisites

Before running this Terraform code, ensure you have:

1. **Azure CLI** installed and authenticated:
   ```bash
   az login
   az account set --subscription "<your-subscription-id>"
   ```

2. **Terraform** installed (v1.3+):
   ```bash
   terraform -version
   ```

3. **Permissions required:**
   - `Application Administrator` or `Global Administrator` in Azure AD
   - `Privileged Role Administrator` to grant Graph app permissions
   - `Owner` or `User Access Administrator` on all subscriptions

4. **Backend Storage Account** must exist:
   - Resource Group: `finomics-rg`
   - Storage Account: `tfstatebucket99090`
   - Container: `finomicscont`

---

## Input Variables

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `application_name` | `string` | — | Display name of the Azure AD App Registration |
| `secret_rotation_days` | `number` | `730` | Days before the client secret rotates |

---

## How to Run

### Step 1 — Update `terraform.tfvars`
```hcl
application_name     = "your-m365-app-name"
secret_rotation_days = 730
```

### Step 2 — Initialize Terraform
```bash
terraform init
```

### Step 3 — Preview Changes
```bash
terraform plan
```

### Step 4 — Apply
```bash
terraform apply
```

### Step 5 — Destroy (if needed)
```bash
terraform destroy
```

---

## Outputs

| Output | Description |
|--------|-------------|
| `application_object_id` | Object ID of the Azure AD Application |
| `client_id` | Application (Client) ID |
| `client_secret` | Client Secret value *(sensitive)* |
| `service_principal_object_id` | Object ID of the Service Principal |
| `subscriptions_assigned` | Subscription IDs where RBAC roles were assigned |
| `graph_permissions_assigned` | List of Microsoft Graph permissions granted |

---

## Backend (State)

| Setting | Value |
|---------|-------|
| Resource Group | `finomics-rg` |
| Storage Account | `tfstatebucket99090` |
| Container | `finomicscont` |
| State Key | `finomics-2/terraform.tfstate` |

---

## Notes

- A **20-second wait** (`time_sleep`) is added after SP creation to ensure Azure propagation before Graph permissions are assigned.
- Microsoft Graph permissions are **Application permissions** (not delegated) — they require admin consent.
- Admin consent is automatically granted via `azuread_app_role_assignment` when an admin applies this config.
