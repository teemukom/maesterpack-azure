<#
.SYNOPSIS
    Checks that virtual machines are protected by Azure Backup.

.DESCRIPTION
    Matches every virtual machine to Azure Backup protected items by full resource ID. A VM
    passes when its protected item is Protected, or IRPending (backup configured, first
    recovery point not yet created). A VM fails when it has no protected item, or when its
    protected item is in any other state, such as ProtectionStopped or ProtectionError.

    Protected items are only visible for vaults the caller can read, so the identity running
    Maester needs Reader on every subscription that holds Recovery Services vaults.

.EXAMPLE
    Test-MtVmAzureBackupProtection
#>
function Test-MtVmAzureBackupProtection {
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    if (!(Test-MtConnection Azure)) {
        Add-MtTestResultDetail -SkippedBecause NotConnectedAzure
        return $null
    }

    $query = @'
resources
| where type =~ 'microsoft.compute/virtualmachines'
| project vmId = tolower(id), name, resourceGroup, subscriptionId, location
| join kind=leftouter (
    recoveryservicesresources
    | where type =~ 'microsoft.recoveryservices/vaults/backupfabrics/protectioncontainers/protecteditems'
    | where properties.dataSourceInfo.datasourceType =~ 'Microsoft.Compute/virtualMachines'
    | project protectedId = tolower(tostring(properties.sourceResourceId)),
              protectionState = tostring(properties.protectionState)
  ) on $left.vmId == $right.protectedId
| extend state = case(isempty(protectedId), 'Not protected',
                      protectionState =~ 'Protected', 'Protected',
                      protectionState =~ 'IRPending', 'Initial backup pending',
                      strcat('Not protected (', protectionState, ')'))
| project name, resourceGroup, subscriptionId, location, state
| order by state asc, name asc
'@

    try {
        $vms = @(Invoke-MtAzureResourceGraphRequest -Query $query)
    }
    catch {
        Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_
        return $null
    }

    if ($vms.Count -eq 0) {
        Add-MtTestResultDetail -Result 'No virtual machines found.'
        return $true
    }

    $passingStates = @('Protected', 'Initial backup pending')
    $unprotected = @($vms | Where-Object { $_.state -notin $passingStates })
    $coverage = Get-MtAzureCoverageText -Compliant ($vms.Count - $unprotected.Count) -Total $vms.Count -Subject 'VMs'

    $testResultMarkdown = if ($unprotected.Count -eq 0) { "Well done. $coverage are protected by Azure Backup." } else { "$coverage are protected by Azure Backup." }
    $testResultMarkdown += "`n`n| State | VMs |`n|---|---|`n"
    foreach ($group in ($vms | Group-Object -Property state | Sort-Object -Property Name)) {
        $testResultMarkdown += "| $($group.Name) | $($group.Count) |`n"
    }

    if ($unprotected.Count -gt 0) {
        $testResultMarkdown += "`n**VMs without Azure Backup protection:**`n`n"
        $testResultMarkdown += ConvertTo-MtAzureMarkdownTable -Rows $unprotected -Columns ([ordered]@{
                'VM'             = 'name'
                'State'          = 'state'
                'Region'         = 'location'
                'Resource group' = 'resourceGroup'
                'Subscription'   = 'subscriptionId'
            })

        if ($unprotected.Count -eq $vms.Count) {
            $testResultMarkdown += "`n> **Note:** No Azure Backup protected items were matched to any VM. If VMs are backed up to vaults in other subscriptions, grant the identity running Maester Reader on those subscriptions."
        }
    }

    Add-MtTestResultDetail -Result $testResultMarkdown
    return $unprotected.Count -eq 0
}
