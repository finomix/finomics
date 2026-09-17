# M365 API Permissions (Existing App) — Terraform Module

## Overview

This Terraform configuration assigns **Microsoft 365 / Microsoft Graph API permissions** to an **already existing** Azure AD Application. It does **not** create a new app — it looks up an existing one by display name and grants the required Graph permissions.

This folder is **fully self-contained** — you only need this folder to run it. No other folders or external module sources are required.

---

## What Gets Created

| Resource | Description |
|----------|-------------|
| `azuread_app_role_assignment` x4 | Microsoft Graph permissions assigned to the existing app's SP |

### Microsoft Graph Permissions Assigned

| Permission | Type |
|------------|------|
| `Directory.Read.All` | Application |
| `Group.Read.All` | Application |
| `Organization.Read.All` | Application |
| `Reports.Read.All` | Application |

> **Note:** These are **Application permissions** (not delegated). Admin consent is automatically granted when applied by an administrator.

---

## Folder Structure

```
m365-api-permissions/
├── modules/
│   └── m365_permissions/          # Grants Graph perms to existing app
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

3. **An existing Azure AD Application** — you'll need its **display name** (not the client ID)

4. **Permissions required:**
   - `Application Administrator` or `Global Administrator` in Azure AD
   - `Privileged Role Administrator` to grant app role assignments (admin consent)

5. **Backend Storage Account** must exist:
   - Resource Group: `finomics-rg`
   - Storage Account: `tfstatebucket99090`
   - Container: `finomicscont`

---

## Input Variables

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `app_display_name` | `string` | — | Display name of the **existing** Azure AD Application |

---

## How to Run

### Step 1 — Update `terraform.tfvars`
```hcl
app_display_name = "your-existing-app-name"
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

### Step 5 — Destroy (removes permissions only, does NOT delete the app)
```bash
terraform destroy
```

---

## Outputs

| Output | Description |
|--------|-------------|
| `application_client_id` | Client ID of the existing application |
| `service_principal_object_id` | Object ID of the existing app's Service Principal |
| `assigned_permissions` | List of Graph permissions that were assigned |

---

## Backend (State)

| Setting | Value |
|---------|-------|
| Resource Group | `finomics-rg` |
| Storage Account | `tfstatebucket99090` |
| Container | `finomicscont` |
| State Key | `finomics-4/terraform.tfstate` |

---

## Notes

- This module is **read-safe** for the application itself — it only adds permissions, never modifies or deletes the app.
- If the permissions are already assigned, Terraform will report no changes.
- To verify permissions were granted, check **Azure Portal → App Registration → API Permissions**.
