<#
.SYNOPSIS
    Checks that regional vCPU quotas have headroom.

.DESCRIPTION
    Finds the subscription and region pairs that contain virtual machines or virtual machine
    scale sets, then reads compute usage for each pair from Azure Resource Manager. The test
    checks Total Regional vCPUs and every VM family with usage above zero, and fails when any
    of them is more than 80 % used. Quotas with a limit of zero are skipped.

    This test makes one Azure Resource Manager call per subscription and region pair, so it
    can take a while in environments with many subscriptions and regions.

.EXAMPLE
    Test-MtComputeQuotaUsage
#>
function Test-MtComputeQuotaUsage {
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    if (!(Test-MtConnection Azure)) {
        Add-MtTestResultDetail -SkippedBecause NotConnectedAzure
        return $null
    }

    $thresholdPercent = 80

    $query = @'
resources
| where type in~ ('microsoft.compute/virtualmachines', 'microsoft.compute/virtualmachinescalesets')
| distinct subscriptionId, location
'@

    try {
        $pairs = @(Invoke-MtAzureResourceGraphRequest -Query $query)
    }
    catch {
        Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_
        return $null
    }

    if ($pairs.Count -eq 0) {
        Add-MtTestResultDetail -Result 'No virtual machines or virtual machine scale sets found, so no compute quotas were checked.'
        return $true
    }

    $quotaRows = @()
    $callErrors = @()
    foreach ($pair in $pairs) {
        $relativeUri = "subscriptions/$($pair.subscriptionId)/providers/Microsoft.Compute/locations/$($pair.location)/usages"
        try {
            $response = Invoke-MtAzureRequest -RelativeUri $relativeUri -ApiVersion '2024-11-01'
        }
        catch {
            $callErrors += "$($pair.subscriptionId) / $($pair.location): $($_.Exception.Message)"
            continue
        }

        foreach ($usage in @($response.value)) {
            $name = [string]$usage.name.value
            $limit = [double]$usage.limit
            $current = [double]$usage.currentValue
            $isRegionalTotal = $name -eq 'cores'
            $isUsedFamily = $name -like '*Family' -and $current -gt 0

            if ($limit -le 0 -or -not ($isRegionalTotal -or $isUsedFamily)) {
                continue
            }

            $quotaRows += [pscustomobject]@{
                SubscriptionId = $pair.subscriptionId
                Region         = $pair.location
                Quota          = [string]$usage.name.localizedValue
                Usage          = "$current / $limit"
                Percent        = 100.0 * $current / $limit
            }
        }
    }

    if ($quotaRows.Count -eq 0 -and $callErrors.Count -gt 0) {
        Add-MtTestResultDetail -SkippedBecause Custom -SkippedCustomReason "All $($callErrors.Count) compute usage request(s) failed. First error: $($callErrors[0])"
        return $null
    }

    $sorted = @($quotaRows | Sort-Object -Property Percent -Descending)
    $overThreshold = @($sorted | Where-Object { $_.Percent -gt $thresholdPercent })
    $columns = [ordered]@{
        'Subscription' = 'SubscriptionId'
        'Region'       = 'Region'
        'Quota'        = 'Quota'
        'Used / limit' = 'Usage'
        '%'            = 'Percent'
    }

    if ($overThreshold.Count -eq 0) {
        $testResultMarkdown = "Well done. No checked vCPU quota is more than $thresholdPercent % used across $($pairs.Count) subscription and region pair(s).`n`n**Fullest quotas (informational):**`n`n"
        $testResultMarkdown += ConvertTo-MtAzureMarkdownTable -Rows $sorted -Columns $columns -MaxRows 5
    }
    else {
        $testResultMarkdown = "$($overThreshold.Count) vCPU quota(s) are more than $thresholdPercent % used.`n`n"
        $testResultMarkdown += ConvertTo-MtAzureMarkdownTable -Rows $overThreshold -Columns $columns
    }

    if ($callErrors.Count -gt 0) {
        $testResultMarkdown += "`n`n> **Warning:** $($callErrors.Count) compute usage request(s) failed and were skipped; results may be incomplete.`n"
        $callErrors | Select-Object -First 5 | ForEach-Object { $testResultMarkdown += "> - $_`n" }
    }

    Add-MtTestResultDetail -Result $testResultMarkdown
    return $overThreshold.Count -eq 0
}
