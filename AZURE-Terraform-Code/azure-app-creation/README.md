# Azure App Creation — Terraform Module

## Overview

This Terraform configuration creates an **Azure AD Application** (App Registration), a **Client Secret**, a **Service Principal**, and assigns **RBAC roles across all Azure subscriptions** in your tenant.

This folder is **fully self-contained** — you only need this folder to run it. No other folders or external module sources are required.

---

## What Gets Created

| Resource | Description |
|----------|-------------|
| `azuread_application` | Azure AD App Registration |
| `azuread_application_password` | Client secret with auto-rotation timer |
| `azuread_service_principal` | Service Principal linked to the app |
| `azurerm_role_assignment` x4 | Roles assigned to SP across **all** subscriptions |

### RBAC Roles Assigned (on every subscription)
- ✅ **Reader**
- ✅ **Cost Management Reader**
- ✅ **Advisor Reviews Reader**
- ✅ **Tag Contributor**

---

## Folder Structure

```
azure-app-creation/
├── modules/
│   ├── azure_ad_app/              # Creates AD App, Secret, Service Principal
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── azure_role_assignments/    # Assigns RBAC roles across all subscriptions
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
├── main.tf                        # Root config — calls both modules
├── variables.tf                   # Input variable declarations
├── outputs.tf                     # Output values
├── backend.tf                     # (reference only — backend is in main.tf)
├── terraform.tfvars               # Default variable values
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
   - `Application Administrator` or `Global Administrator` role in Azure AD (to create App Registrations)
   - `Owner` or `User Access Administrator` on all subscriptions (to assign RBAC roles)

4. **Backend Storage Account** must exist:
   - Resource Group: `finomics-rg`
   - Storage Account: `tfstatebucket99090`
   - Container: `finomicscont`

---

## Input Variables

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `application_name` | `string` | — | Display name of the Azure AD App Registration |
| `secret_rotation_days` | `number` | `730` | Days before the client secret rotates (2 years default) |

---

## How to Run

### Step 1 — Update `terraform.tfvars`
```hcl
application_name     = "your-app-name"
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
| `client_secret` | Client Secret value *(sensitive — use carefully)* |
| `service_principal_object_id` | Object ID of the Service Principal |
| `subscriptions_assigned` | List of subscription IDs where roles were assigned |

To retrieve sensitive outputs:
```bash
terraform output client_secret
```

---

## Backend (State)

| Setting | Value |
|---------|-------|
| Resource Group | `finomics-rg` |
| Storage Account | `tfstatebucket99090` |
| Container | `finomicscont` |
| State Key | `finomics/terraform.tfstate` |

---

## Notes

- The `time_sleep` resource waits **20 seconds** after SP creation before assigning roles — this avoids Azure propagation race conditions.
- Secret `end_date` uses `ignore_changes` so Terraform won't try to recreate it on every plan.
- Roles are assigned across **all** subscriptions discovered via `azurerm_subscriptions` data source.
