<#
.SYNOPSIS
    Checks for App Service certificates that are expired or expire within 30 days.

.DESCRIPTION
    Reads Microsoft.Web/certificates resources from Azure Resource Graph. Certificates
    imported from Azure Key Vault are labelled "Key Vault"; they still count toward the
    result, because an upcoming expiry means either the Key Vault certificate was not renewed
    or App Service has not synced the renewed version.

.EXAMPLE
    Test-MtAppServiceCertificateExpiry
#>
function Test-MtAppServiceCertificateExpiry {
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    if (!(Test-MtConnection Azure)) {
        Add-MtTestResultDetail -SkippedBecause NotConnectedAzure
        return $null
    }

    $thresholdDays = 30

    $query = @'
resources
| where type =~ 'microsoft.web/certificates'
| extend exp = todatetime(properties.expirationDate)
| extend daysLeft = datetime_diff('day', exp, now()),
         source = iff(isnotempty(tostring(properties.keyVaultId)), 'Key Vault', 'App Service'),
         hostNames = strcat_array(properties.hostNames, ', ')
| project name, resourceGroup, subscriptionId, expiry = format_datetime(exp, 'yyyy-MM-dd'), daysLeft, source, hostNames
| order by daysLeft asc
'@

    try {
        $certificates = @(Invoke-MtAzureResourceGraphRequest -Query $query)
    }
    catch {
        Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_
        return $null
    }

    if ($certificates.Count -eq 0) {
        Add-MtTestResultDetail -Result 'No App Service certificates found.'
        return $true
    }

    $expiring = @($certificates | Where-Object { $null -ne $_.daysLeft -and [int]$_.daysLeft -le $thresholdDays } | ForEach-Object {
            $days = [int]$_.daysLeft
            [pscustomobject]@{
                Name           = $_.name
                Expiry         = $_.expiry
                DaysLeft       = if ($days -lt 0) { "Expired $(-$days) day(s) ago" } else { [string]$days }
                Source         = $_.source
                HostNames      = $_.hostNames
                ResourceGroup  = $_.resourceGroup
                SubscriptionId = $_.subscriptionId
            }
        })
    $unknown = @($certificates | Where-Object { $null -eq $_.daysLeft })

    if ($expiring.Count -eq 0) {
        $testResultMarkdown = "Well done. None of the $($certificates.Count) App Service certificates expire within $thresholdDays days."
    }
    else {
        $testResultMarkdown = "$($expiring.Count) of $($certificates.Count) App Service certificate(s) are expired or expire within $thresholdDays days.`n`n"
        $testResultMarkdown += ConvertTo-MtAzureMarkdownTable -Rows $expiring -Columns ([ordered]@{
                'Expires'        = 'Expiry'
                'Days left'      = 'DaysLeft'
                'Certificate'    = 'Name'
                'Source'         = 'Source'
                'Host names'     = 'HostNames'
                'Resource group' = 'ResourceGroup'
                'Subscription'   = 'SubscriptionId'
            })

        if (@($expiring | Where-Object { $_.Source -eq 'Key Vault' }).Count -gt 0) {
            $testResultMarkdown += "`nFor certificates with source **Key Vault**, see *Key Vault-backed certificates* in the test help."
        }
    }

    if ($unknown.Count -gt 0) {
        $testResultMarkdown += "`n`n> **Warning:** $($unknown.Count) certificate(s) have no readable expiration date and were not evaluated: $(($unknown.name | Select-Object -First 10) -join ', ')"
    }

    Add-MtTestResultDetail -Result $testResultMarkdown
    return $expiring.Count -eq 0
}
