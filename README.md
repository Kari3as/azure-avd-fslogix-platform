# azure-avd-fslogix-platform

Infrastructure as code for an Azure Virtual Desktop and FSLogix platform, built layer by layer with Bicep and deployed through GitHub Actions.

## VM layer

A parameterized Windows Server 2022 VM, deployed into an existing virtual network with Bicep and delivered through a GitHub Actions pipeline.

### Files

- `infra/vnet.bicep`: virtual network `vnet-avd-lab` (10.10.0.0/16) with subnet `snet-avd` (10.10.1.0/24)
- `infra/vm.bicep`: NIC and VM; references the existing VNet and subnet
- `infra/vm.bicepparam`: parameter values (VM name, admin user); the admin password comes from the `ADMIN_PASSWORD` environment variable
- `.github/workflows/deploy-vm.yml`: the pipeline

### Pipeline

- Pull request to `main`: runs `az deployment group what-if` and shows the planned changes.
- Merge to `main`: runs `az deployment group create` and deploys.
- Both only run when `infra/**` or the workflow file changes.

### Authentication

- The workflow signs in to Azure with OIDC (federated credentials), so no Azure credentials are stored in GitHub.
- The identity is a user-assigned managed identity with two federated credentials, one for pull requests and one for the `main` branch.
- It has the Contributor role on the lab resource group only.
- A managed identity is used instead of an app registration because the university tenant blocks app registrations.
- The admin password is a GitHub secret, passed to the deployment as an environment variable.

### Decisions and constraints

- Region: `spaincentral`. The Azure for Students subscription only allows a few regions. The region is taken from the resource group, not hard-coded.
- Size: `Standard_D2s_v4`, which fits the subscription's vCPU quota.
- `deleteOption: 'Delete'` on the OS disk and the NIC, so deleting the VM leaves no billable resources behind.
- The VM has no public IP.

### Cost control

The VM is created for testing and deleted afterwards. The lab resource group stays, because the role assignment is scoped to it.