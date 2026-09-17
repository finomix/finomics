# Microsoft 365 App Creation — Terraform Module

## Overview

This Terraform configuration creates a **Microsoft 365-integrated Azure AD Application** with a **Client Secret**, **Service Principal**, and assigns **Microsoft Graph API permissions** required for M365 data access (users, groups, organization info, reports).

This folder is **fully self-contained** — you only need this folder to run it. No other folders or external module sources are required.

---

## What Gets Created

| Resource | Description |
|----------|-------------|
| `azuread_application` | Azure AD App Registration |
| `azuread_application_password` | Client secret with auto-rotation timer |
| `azuread_service_principal` | Service Principal linked to the app |
| `azuread_app_role_assignment` x4 | Microsoft Graph API permissions |

### Microsoft Graph Permissions Assigned

| Permission | Type |
|------------|------|
| `Directory.Read.All` | Application |
| `Group.Read.All` | Application |
| `Organization.Read.All` | Application |
| `Reports.Read.All` | Application |

---

## Folder Structure

```
microsoft365-app-creation/
├── modules/
│   ├── azure_ad_app/              # Creates AD App, Secret, Service Principal
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── msgraph_permissions/       # Assigns Microsoft Graph API permissions
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
├── main.tf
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
   - `Privileged Role Administrator` to grant app role assignments (admin consent)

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
| `graph_permissions_assigned` | List of Microsoft Graph permissions granted |

To retrieve sensitive output:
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
| State Key | `finomics-5/terraform.tfstate` |

---

## Notes

- A **20-second wait** (`time_sleep`) is added after SP creation before Graph permissions are assigned — this avoids Azure propagation race conditions.
- Microsoft Graph permissions are **Application permissions** — they require admin consent, which is automatically granted when this is applied by an admin account.
- After `terraform apply`, use the `client_id` and `client_secret` outputs to configure your M365 integration.

## Difference From Other App Creation Folders

| Folder | RBAC Roles | Graph Perms | Fabric/Power BI | Blob Storage |
|--------|-----------|-------------|-----------------|--------------|
| `azure-app-creation` | ✅ | ❌ | ❌ | ❌ |
| `azure-app-with-m365` | ✅ | ✅ | ❌ | ❌ |
| `azure-app-fabric-onelake` | ✅ | Partial | ✅ | ❌ |
| **`microsoft365-app-creation`** | ❌ | ✅ | ❌ | ❌ |
