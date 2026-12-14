<#
.SYNOPSIS
    Checks that PostgreSQL or MySQL Flexible Servers use zone-redundant high availability.

.DESCRIPTION
    Reads Flexible Servers from Azure Resource Graph. Servers that cannot use zone-redundant
    HA are reported as not eligible and are not counted: Burstable-tier servers, read
    replicas, and servers in regions without availability zones. An eligible server passes
    only with ZoneRedundant HA; same-zone HA and no HA fail.

    Read replicas are identified by properties.replicationRole: any value other than None,
    Primary or Source is treated as a replica.

.PARAMETER Engine
    PostgreSQL or MySQL.

.EXAMPLE
    Test-MtFlexibleServerZoneRedundantHa -Engine PostgreSQL
#>
function Test-MtFlexibleServerZoneRedundantHa {
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)]
        [ValidateSet('PostgreSQL', 'MySQL')]
        [string]$Engine
    )

    if (!(Test-MtConnection Azure)) {
        Add-MtTestResultDetail -SkippedBecause NotConnectedAzure
        return $null
    }

    $resourceType = if ($Engine -eq 'PostgreSQL') { 'microsoft.dbforpostgresql/flexibleservers' } else { 'microsoft.dbformysql/flexibleservers' }
    $zonalRegions = Get-MtAzureZonalRegion -AsKqlList

    $query = @"
resources
| where type =~ '$resourceType'
| extend tier = tostring(sku.tier),
         haMode = tostring(properties.highAvailability.mode),
         role = tostring(properties.replicationRole),
         zonalRegion = location in~ ($zonalRegions)
| extend isReplica = isnotempty(role) and role !in~ ('None', 'Primary', 'Source')
| extend state = case(tier =~ 'Burstable', 'Not eligible: Burstable tier',
                      isReplica, 'Not eligible: read replica',
                      not(zonalRegion), 'Not eligible: region without zones',
                      haMode =~ 'ZoneRedundant', 'Zone-redundant HA',
                      haMode =~ 'SameZone', 'Same-zone HA',
                      'No HA')
| project name, resourceGroup, subscriptionId, location, tier, state
| order by state asc, name asc
"@

    try {
        $servers = @(Invoke-MtAzureResourceGraphRequest -Query $query)
    }
    catch {
        Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_
        return $null
    }

    if ($servers.Count -eq 0) {
        Add-MtTestResultDetail -Result "No $Engine Flexible Servers found."
        return $true
    }

    $notEligible = @($servers | Where-Object { $_.state -like 'Not eligible*' })
    $eligible = @($servers | Where-Object { $_.state -notlike 'Not eligible*' })
    $failing = @($eligible | Where-Object { $_.state -ne 'Zone-redundant HA' })

    if ($eligible.Count -eq 0) {
        $testResultMarkdown = "No $Engine Flexible Servers are eligible for zone-redundant HA. $($notEligible.Count) server(s) are not eligible."
    }
    else {
        $coverage = Get-MtAzureCoverageText -Compliant ($eligible.Count - $failing.Count) -Total $eligible.Count -Subject "eligible $Engine servers"
        $testResultMarkdown = if ($failing.Count -eq 0) { "Well done. $coverage have zone-redundant HA." } else { "$coverage have zone-redundant HA." }
        if ($notEligible.Count -gt 0) {
            $testResultMarkdown += " $($notEligible.Count) server(s) are not eligible and not counted."
        }
    }

    $testResultMarkdown += "`n`n| State | Servers |`n|---|---|`n"
    foreach ($group in ($servers | Group-Object -Property state | Sort-Object -Property Name)) {
        $testResultMarkdown += "| $($group.Name) | $($group.Count) |`n"
    }

    if ($failing.Count -gt 0) {
        $testResultMarkdown += "`n**Eligible servers without zone-redundant HA:**`n`n"
        $testResultMarkdown += ConvertTo-MtAzureMarkdownTable -Rows $failing -Columns ([ordered]@{
                'Server'         = 'name'
                'State'          = 'state'
                'Tier'           = 'tier'
                'Region'         = 'location'
                'Resource group' = 'resourceGroup'
                'Subscription'   = 'subscriptionId'
            })
    }

    Add-MtTestResultDetail -Result $testResultMarkdown
    return $failing.Count -eq 0
}
