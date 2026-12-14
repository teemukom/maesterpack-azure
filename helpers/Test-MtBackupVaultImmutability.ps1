<#
.SYNOPSIS
    Checks that Recovery Services vaults and Backup vaults have immutability enabled.

.DESCRIPTION
    Reads both vault types from Azure Resource Graph. A vault passes when immutability is
    Unlocked or Locked, and fails when it is Disabled or was never configured. Unlocked
    immutability can still be turned off; locking makes it permanent.

.EXAMPLE
    Test-MtBackupVaultImmutability
#>
function Test-MtBackupVaultImmutability {
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    if (!(Test-MtConnection Azure)) {
        Add-MtTestResultDetail -SkippedBecause NotConnectedAzure
        return $null
    }

    $query = @'
resources
| where type in~ ('microsoft.recoveryservices/vaults', 'microsoft.dataprotection/backupvaults')
| extend imm = tostring(properties.securitySettings.immutabilitySettings.state),
         vaultType = iff(type =~ 'microsoft.recoveryservices/vaults', 'Recovery Services', 'Backup')
| extend state = case(imm =~ 'Locked', 'Locked',
                      imm =~ 'Unlocked', 'Unlocked',
                      'Not enabled')
| project name, vaultType, state, resourceGroup, subscriptionId
| order by vaultType asc, name asc
'@

    try {
        $vaults = @(Invoke-MtAzureResourceGraphRequest -Query $query)
    }
    catch {
        Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_
        return $null
    }

    if ($vaults.Count -eq 0) {
        Add-MtTestResultDetail -Result 'No Recovery Services vaults or Backup vaults found.'
        return $true
    }

    $notEnabled = @($vaults | Where-Object { $_.state -eq 'Not enabled' })
    $coverage = Get-MtAzureCoverageText -Compliant ($vaults.Count - $notEnabled.Count) -Total $vaults.Count -Subject 'backup vaults'

    $testResultMarkdown = if ($notEnabled.Count -eq 0) { "Well done. $coverage have immutability enabled." } else { "$coverage have immutability enabled." }
    $testResultMarkdown += "`n`n| State | Vaults |`n|---|---|`n"
    foreach ($state in 'Locked', 'Unlocked', 'Not enabled') {
        $testResultMarkdown += "| $state | $(@($vaults | Where-Object { $_.state -eq $state }).Count) |`n"
    }

    if ($notEnabled.Count -gt 0) {
        $testResultMarkdown += "`n**Vaults without immutability:**`n`n"
        $testResultMarkdown += ConvertTo-MtAzureMarkdownTable -Rows $notEnabled -Columns ([ordered]@{
                'Vault'          = 'name'
                'Type'           = 'vaultType'
                'Resource group' = 'resourceGroup'
                'Subscription'   = 'subscriptionId'
            })
    }

    Add-MtTestResultDetail -Result $testResultMarkdown
    return $notEnabled.Count -eq 0
}
