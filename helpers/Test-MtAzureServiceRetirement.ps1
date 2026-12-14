<#
.SYNOPSIS
    Reports active Azure service retirement advisories for the visible subscriptions.

.DESCRIPTION
    Reads active Service Health retirement advisories from Azure Resource Graph. Each
    advisory is reported once, with the number of affected subscriptions. Active advisories
    require investigation because their event end dates are not reliable retirement dates.

    Service Health reports retirements per subscription, not per resource. Resources that
    Azure Advisor flags in its preview ServiceUpgradeAndRetirement subcategory are listed as
    information only and never change the result.

.EXAMPLE
    Test-MtAzureServiceRetirement
#>
function Test-MtAzureServiceRetirement {
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    if (!(Test-MtConnection Azure)) {
        Add-MtTestResultDetail -SkippedBecause NotConnectedAzure
        return $null
    }

    $retirementQuery = @'
servicehealthresources
| where type =~ 'microsoft.resourcehealth/events'
| where properties.EventType =~ 'HealthAdvisory'
    and properties.EventSubType =~ 'Retirement'
    and properties.Status =~ 'Active'
| summarize ['title'] = take_any(tostring(properties.Title)),
            advisoryEnd = max(todatetime(properties.ImpactMitigationTime)),
            subscriptionCount = dcount(subscriptionId)
          by trackingId = name
| project trackingId, advisoryEnd = format_datetime(advisoryEnd, 'yyyy-MM-dd'), ['title'], subscriptionCount
| order by trackingId asc
'@

    try {
        $retirements = @(Invoke-MtAzureResourceGraphRequest -Query $retirementQuery)
    }
    catch {
        Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_
        return $null
    }

    $advisorQuery = @'
advisorresources
| where type =~ 'microsoft.advisor/recommendations'
| where tostring(properties.extendedProperties.recommendationSubCategory) == 'ServiceUpgradeAndRetirement'
| summarize resources = count(),
            impact = take_any(tostring(properties.impact))
          by problem = tostring(properties.shortDescription.problem)
| order by resources desc
'@

    $advisorGroups = @()
    $advisorError = $null
    try {
        $advisorGroups = @(Invoke-MtAzureResourceGraphRequest -Query $advisorQuery)
    }
    catch {
        $advisorError = $_.Exception.Message
    }

    if ($retirements.Count -eq 0) {
        $testResultMarkdown = 'Well done. No active Azure retirement advisories were found.'
    }
    else {
        $testResultMarkdown = "$($retirements.Count) active Azure retirement advisory/advisories require investigation.`n`n"
        $testResultMarkdown += ConvertTo-MtAzureMarkdownTable -Rows $retirements -Columns ([ordered]@{
                'Advisory end (latest)' = 'advisoryEnd'
                'Advisory'              = 'title'
                'Subscriptions'         = 'subscriptionCount'
                'Tracking ID'           = 'trackingId'
            }) -MaxRows $retirements.Count
        $testResultMarkdown += "`nThe advisory end is not necessarily the retirement date. Check each notice for its deadline."
    }

    $testResultMarkdown += "`n`nSee all notices in [Service Health > Health advisories](https://portal.azure.com/#view/Microsoft_Azure_Health/AzureHealthBrowseBlade/~/healthAdvisories)."

    if ($advisorGroups.Count -gt 0) {
        $testResultMarkdown += "`n`n**Resources flagged by Azure Advisor (preview, informational):**`n"
        foreach ($group in ($advisorGroups | Select-Object -First 10)) {
            $testResultMarkdown += "- $($group.problem): $($group.resources) resource(s) ($($group.impact))`n"
        }
        if ($advisorGroups.Count -gt 10) {
            $testResultMarkdown += "- +$($advisorGroups.Count - 10) more`n"
        }
    }

    if ($advisorError) {
        $testResultMarkdown += "`n`n> **Warning:** The Azure Advisor query failed, so the informational resource list is missing: $advisorError"
    }

    Add-MtTestResultDetail -Investigate:($retirements.Count -gt 0) -Result $testResultMarkdown
    return $retirements.Count -eq 0
}
