A virtual machine that is stopped but not deallocated keeps its compute allocation, and its compute is still billed. This happens when a VM is shut down from inside the guest operating system, or stopped with a command that does not deallocate it. This custom test fails when any virtual machine is in the `PowerState/stopped` state.

**Local custom check**

### Remediation action:

1. In the [Azure portal](https://portal.azure.com), open the virtual machine and select **Stop**. Stopping from the portal deallocates the VM.
2. Delete the VM instead if it is no longer needed.
3. To stop VMs on a schedule, use auto-shutdown or Start/Stop VMs, which deallocate.

Using Azure CLI:
`az vm deallocate --resource-group <resource-group> --name <vm>`

#### Related links

- [States and billing status of Azure Virtual Machines](https://learn.microsoft.com/en-us/azure/virtual-machines/states-billing)

<!--- Results --->

%TestResult%
