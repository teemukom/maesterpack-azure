Virtual machines should be protected by Azure Backup so they can be restored after deletion, corruption or ransomware. This custom test matches every virtual machine to Azure Backup protected items by full resource ID. A VM passes when its backup state is **Protected**, or **Initial backup pending** (backup configured, first recovery point not yet created). A VM fails when it has no backup, or when its backup is in any other state, such as protection stopped or protection error. The report shows how many VMs are protected and lists those that are not.

**Local custom check**

Related APRL recommendation: *Backup VMs with Azure Backup service*. The upstream query matches VMs by name only, so a VM without backup can be missed when another VM with the same name is protected. This test matches by full resource ID instead, and also reports VMs whose protection has stopped.

> **Permissions:** Backup items are only visible for vaults the identity running Maester can read. Grant Reader on every subscription that holds Recovery Services vaults, including any central backup subscription; otherwise, VMs backed up there show as not protected.

### Remediation action:

1. In the [Azure portal](https://portal.azure.com), open **Backup center** and select **+ Backup**.
2. Choose **Azure Virtual Machines**, select a Recovery Services vault and a backup policy, and add the unprotected VMs.
3. For VMs whose protection has stopped, resume backup if the VM is still needed.
4. Use Azure Policy to configure backup automatically for new VMs.

#### Related links

- [Back up Azure VMs in a Recovery Services vault](https://learn.microsoft.com/en-us/azure/backup/backup-azure-arm-vms-prepare)
- [Auto-enable backup on VM creation using Azure Policy](https://learn.microsoft.com/en-us/azure/backup/backup-azure-auto-enable-backup)
- [APRL: Virtual Machines](https://azure.github.io/Azure-Proactive-Resiliency-Library-v2/azure-resources/Compute/virtualMachines/)

<!--- Results --->

%TestResult%
