<#
.SYNOPSIS
    Checks for virtual machines that are stopped but not deallocated.

.DESCRIPTION
    A virtual machine shut down from inside the guest OS, or stopped without deallocation,
    stays in the PowerState/stopped state and its compute is still billed. The test fails
    when any virtual machine is in that state.

.EXAMPLE
    Test-MtVmStoppedNotDeallocated
#>
function Test-MtVmStoppedNotDeallocated {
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
| where properties.extended.instanceView.powerState.code =~ 'PowerState/stopped'
| project name, vmSize = tostring(properties.hardwareProfile.vmSize), resourceGroup, subscriptionId, location
| order by subscriptionId asc, name asc
'@

    try {
        $stoppedVms = @(Invoke-MtAzureResourceGraphRequest -Query $query)
    }
    catch {
        Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_
        return $null
    }

    if ($stoppedVms.Count -eq 0) {
        Add-MtTestResultDetail -Result 'Well done. No virtual machines are stopped without being deallocated.'
        return $true
    }

    $testResultMarkdown = "$($stoppedVms.Count) virtual machine(s) are stopped but not deallocated, so their compute is still billed.`n`n"
    $testResultMarkdown += ConvertTo-MtAzureMarkdownTable -Rows $stoppedVms -Columns ([ordered]@{
            'VM'             = 'name'
            'Size'           = 'vmSize'
            'Region'         = 'location'
            'Resource group' = 'resourceGroup'
            'Subscription'   = 'subscriptionId'
        })

    Add-MtTestResultDetail -Result $testResultMarkdown
    return $false
}
