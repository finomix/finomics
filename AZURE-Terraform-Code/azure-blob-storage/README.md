# Azure Blob Storage (ADLS Gen2) — Terraform Module

## Overview

This Terraform configuration creates an **Azure Data Lake Storage Gen2 (ADLS Gen2)** environment for the **Focus & CUR** datasets. It provisions a Resource Group, Storage Account with Hierarchical Namespace, a Blob container, grants the **Storage Blob Data Reader** role to an existing App Registration, and sets **POSIX ACLs** on the `focus/` directory.

This folder is **fully self-contained** — you only need this folder to run it. No other folders or external module sources are required.

---

## What Gets Created

| Resource | Description |
|----------|-------------|
| `azurerm_resource_group` | Azure Resource Group |
| `azurerm_storage_account` | ADLS Gen2 Storage Account (HNS enabled, RAGRS, HTTPS only) |
| `azurerm_storage_container` | Private Blob Container (filesystem) |
| `azurerm_role_assignment` | Storage Blob Data Reader for the App SP |
| `azurerm_storage_data_lake_gen2_path` | `focus/` directory with POSIX ACLs |

### ACL Permissions on `focus/` Directory

| Principal | Permissions | Scope |
|-----------|-------------|-------|
| App Service Principal | `r-x` | `access` + `default` |
| Group | `r-x` | `access` + `default` |
| Other | `---` | `access` + `default` |

---

## Folder Structure

```
azure-blob-storage/
├── modules/
│   └── storage_adls/              # ADLS Gen2 storage, container, RBAC, ACLs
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

3. **An existing App Registration** — you'll need its `Client ID` (`app_client_id`)

4. **Permissions required:**
   - `Contributor` role on the target subscription (to create Resource Group and Storage Account)
   - `User Access Administrator` (to assign Storage Blob Data Reader)
   - `Storage Blob Data Owner` on the storage account (to set ACLs)

5. **Backend Storage Account** must exist:
   - Resource Group: `finomics-rg`
   - Storage Account: `tfstatebucket99090`
   - Container: `finomicscont`

---

## Input Variables

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `resource_group_name` | `string` | — | Name of the Azure Resource Group to create |
| `location` | `string` | — | Azure region (e.g., `eastus`, `westeurope`) |
| `storage_account_name` | `string` | — | Storage Account name — globally unique, lowercase, 3-24 chars |
| `container_name` | `string` | — | Name of the Blob container (ADLS filesystem) |
| `app_client_id` | `string` | — | Client ID of the App Registration for RBAC + ACL |

---

## How to Run

### Step 1 — Update `terraform.tfvars`
```hcl
resource_group_name  = "your-resource-group"
location             = "eastus"
storage_account_name = "yourstorageaccountname"   # globally unique
container_name       = "your-container"
app_client_id        = "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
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
| `storage_account_name` | Name of the created Storage Account |
| `storage_account_id` | Resource ID of the Storage Account |
| `container_name` | Name of the created Blob container |
| `connection_string` | Primary connection string *(sensitive)* |
| `resource_group_name` | Name of the created Resource Group |

To retrieve sensitive output:
```bash
terraform output connection_string
```

---

## Backend (State)

| Setting | Value |
|---------|-------|
| Resource Group | `finomics-rg` |
| Storage Account | `tfstatebucket99090` |
| Container | `finomicscont` |
| State Key | `finomics-3/terraform.tfstate` |

---

## Notes

- **HNS (Hierarchical Namespace)** is enabled — this is what makes it ADLS Gen2 (not just Blob Storage).
- **RAGRS** replication provides read-access geo-redundant storage for high availability.
- The `focus/` directory ACL uses `default` scope to ensure new files/subdirs inherit the same permissions.
- The `storage_account_name` must be **globally unique** across all of Azure — use something distinctive.
