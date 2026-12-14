# Changelog

Changes to this pack are recorded here.

## Unreleased

- Add nine custom read-only checks: active Azure service retirement advisories, AKS Kubernetes version support, App Service certificate expiry, regional vCPU quota headroom, backup vault immutability, VMs stopped but not deallocated, VM Azure Backup protection, and zone-redundant HA for PostgreSQL and MySQL Flexible Servers.
- Report coverage as "x of y (z %)" for the VM backup, backup vault immutability and Flexible Server HA checks.
- Behaviour change: MP.AZR.1023 now also reports Azure Backup items still under active protection for virtual machines that no longer exist. Tenants that passed it before may now receive an Investigate result.
- Explain why individual checks matter in test help, and use concise labels to distinguish local custom checks from APRL-mapped checks.
- Use Maester 3.0.0 stable for the devcontainer and CI setup.

## 0.1.1

- Add an automated APRL-mapped check for Azure Container Registry anonymous pull access.
- Add seven custom read-only checks for Storage, App Service, Container Registry, NSG, AKS, Key Vault, and blob data-protection configurations.

## 0.1.0

- Include 37 read-only checks mapped to automated upstream APRL recommendations and retain 18 local custom controls.
- Clearly distinguish APRL-mapped recommendations from local custom controls.
- Map SQL geo-replication to APRL GUID `74c2491d-048b-0041-a140-935960220e20`, retaining the safer replication-link implementation.
- Add Dev Container setup and GitHub Actions pack validation.