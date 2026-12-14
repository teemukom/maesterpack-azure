When a regional vCPU quota is exhausted, new virtual machines, scale-out operations and AKS node pool scaling fail. This custom test reads compute usage for every subscription and region that contains virtual machines or virtual machine scale sets. It checks **Total Regional vCPUs** and every VM family with usage above zero, and fails when any of them is more than 80 % used. Quotas with a limit of zero are skipped. When the test passes, the five fullest quotas are shown as information.

**Local custom check**

> **Run time:** This test reads compute quota with one Azure Resource Manager call per subscription and region that contains virtual machines or virtual machine scale sets. In large environments with many subscriptions and regions this can add a noticeable amount of time to a Maester run, typically under a second per call. Regions without compute resources are not queried.

### Remediation action:

1. In the [Azure portal](https://portal.azure.com), open **Quotas** and select **Compute**.
2. Filter by the subscription and region from the report and select the quota.
3. Request a quota increase, or free capacity by deallocating or deleting unused virtual machines.

Using Azure CLI:
`az vm list-usage --location <region> --output table`

#### Related links

- [Increase VM-family vCPU quotas](https://learn.microsoft.com/en-us/azure/quotas/per-vm-quota-requests)
- [Increase regional vCPU quotas](https://learn.microsoft.com/en-us/azure/quotas/regional-quota-requests)

<!--- Results --->

%TestResult%
