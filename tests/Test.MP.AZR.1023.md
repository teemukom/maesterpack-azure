Orphaned resources — unattached managed disks, unassociated Standard public IP addresses, empty App Service Plans, disk snapshots without a source disk, and Azure Backup items still under active protection for virtual machines that no longer exist — generate ongoing charges without contributing to any workload and should be removed.

**Local custom check**

### Remediation action:

1. In the [Azure portal](https://portal.azure.com), navigate to **Disks** and filter by **Disk state = Unattached**. Delete disks that are confirmed to be unused (take a snapshot first if needed).
2. Navigate to **Public IP addresses** and filter by **Association = Not associated**. Delete any Standard SKU IPs that are no longer needed.
3. Navigate to **App Service plans** and identify plans with zero apps. Delete empty plans to stop incurring compute charges.
4. Navigate to **Snapshots** and remove any snapshots whose source disk no longer exists and that are not needed for recovery.
5. In **Backup center**, open **Backup instances** and find items for deleted VMs. Stop protection and delete the backup data, or stop protection and retain the data if it must be kept for compliance. Items with protection stopped are not reported. Backup items are only visible for vaults the identity running Maester can read.
6. Use Azure Advisor recommendations under **Cost** to get a consolidated list of orphaned resources across subscriptions.

#### Related links

- [Manage and reduce costs for Azure reservations](https://learn.microsoft.com/en-us/azure/cost-management-billing/costs/manage-reserved-capacity)

<!--- Results --->

%TestResult%
