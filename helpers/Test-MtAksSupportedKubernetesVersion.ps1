<#
.SYNOPSIS
    Checks that AKS clusters run a Kubernetes minor version supported for their support plan.

.DESCRIPTION
    Reads AKS clusters from Azure Resource Graph and, for each region that has clusters, reads
    the currently available Kubernetes versions from Azure Resource Manager. A cluster fails
    when its minor version is no longer listed for its region, or when the minor version is
    listed only for a different support plan (for example, a KubernetesOfficial cluster on a
    version available only with AKS Long Term Support).

    Clusters on a supported minor version with a newer patch available are reported as
    information only.

.EXAMPLE
    Test-MtAksSupportedKubernetesVersion
#>
function Test-MtAksSupportedKubernetesVersion {
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    if (!(Test-MtConnection Azure)) {
        Add-MtTestResultDetail -SkippedBecause NotConnectedAzure
        return $null
    }

    $query = @'
resources
| where type =~ 'microsoft.containerservice/managedclusters'
| extend current = tostring(coalesce(properties.currentKubernetesVersion, properties.kubernetesVersion)),
         supportPlan = tostring(properties.supportPlan)
| extend supportPlan = iff(isempty(supportPlan), 'KubernetesOfficial', supportPlan)
| project name, resourceGroup, subscriptionId, location, current, supportPlan
'@

    try {
        $clusters = @(Invoke-MtAzureResourceGraphRequest -Query $query)
    }
    catch {
        Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_
        return $null
    }

    if ($clusters.Count -eq 0) {
        Add-MtTestResultDetail -Result 'No AKS clusters found.'
        return $true
    }

    # The supported-version list is per region, so read it once per region.
    $versionsByRegion = @{}
    foreach ($regionGroup in ($clusters | Group-Object -Property location)) {
        $region = $regionGroup.Name
        $subscriptionId = $regionGroup.Group[0].subscriptionId
        $relativeUri = "subscriptions/$subscriptionId/providers/Microsoft.ContainerService/locations/$region/kubernetesVersions"
        try {
            $response = Invoke-MtAzureRequest -RelativeUri $relativeUri -ApiVersion '2026-06-01'
        }
        catch {
            Add-MtTestResultDetail -SkippedBecause Error -SkippedError $_
            return $null
        }

        $minorVersions = @{}
        foreach ($entry in @($response.values)) {
            $patches = @($entry.patchVersions.PSObject.Properties.Name | Where-Object { $_ -as [version] })
            $minorVersions[[string]$entry.version] = [pscustomobject]@{
                SupportPlans = @($entry.capabilities.supportPlan)
                LatestPatch  = $patches | Sort-Object { [version]$_ } | Select-Object -Last 1
            }
        }
        $versionsByRegion[$region] = $minorVersions
    }

    $unsupported = @()
    $patchAvailable = @()
    foreach ($cluster in $clusters) {
        $parts = ([string]$cluster.current).Split('.')
        $minor = if ($parts.Count -ge 2) { "$($parts[0]).$($parts[1])" } else { [string]$cluster.current }
        $entry = $versionsByRegion[$cluster.location][$minor]

        $reason = $null
        if ($null -eq $entry) {
            $reason = "Kubernetes $minor is no longer available in $($cluster.location)"
        }
        elseif ($entry.SupportPlans -notcontains $cluster.supportPlan) {
            $reason = "Kubernetes $minor is available only with $($entry.SupportPlans -join ', ')"
        }

        if ($reason) {
            $unsupported += [pscustomobject]@{
                Name           = $cluster.name
                Region         = $cluster.location
                Version        = $cluster.current
                Plan           = $cluster.supportPlan
                Reason         = $reason
                ResourceGroup  = $cluster.resourceGroup
                SubscriptionId = $cluster.subscriptionId
            }
        }
        elseif ($entry.LatestPatch -and ($cluster.current -as [version]) -and ([version]$cluster.current -lt [version]$entry.LatestPatch)) {
            $patchAvailable += [pscustomobject]@{
                Name    = $cluster.name
                Current = $cluster.current
                Latest  = $entry.LatestPatch
            }
        }
    }

    $supportedCount = $clusters.Count - $unsupported.Count
    $coverage = Get-MtAzureCoverageText -Compliant $supportedCount -Total $clusters.Count -Subject 'AKS clusters'

    if ($unsupported.Count -eq 0) {
        $testResultMarkdown = "Well done. $coverage run a Kubernetes version supported for their support plan."
    }
    else {
        $testResultMarkdown = "$coverage run a Kubernetes version supported for their support plan. $($unsupported.Count) cluster(s) are outside support.`n`n"
        $testResultMarkdown += ConvertTo-MtAzureMarkdownTable -Rows $unsupported -Columns ([ordered]@{
                'Cluster'        = 'Name'
                'Region'         = 'Region'
                'Version'        = 'Version'
                'Plan'           = 'Plan'
                'Reason'         = 'Reason'
                'Resource group' = 'ResourceGroup'
                'Subscription'   = 'SubscriptionId'
            })
    }

    if ($patchAvailable.Count -gt 0) {
        $testResultMarkdown += "`n`n$($patchAvailable.Count) cluster(s) on supported versions have newer patches available (informational):`n"
        foreach ($cluster in ($patchAvailable | Select-Object -First 10)) {
            $testResultMarkdown += "- $($cluster.Name): $($cluster.Current) -> $($cluster.Latest)`n"
        }
        if ($patchAvailable.Count -gt 10) {
            $testResultMarkdown += "- +$($patchAvailable.Count - 10) more`n"
        }
    }

    Add-MtTestResultDetail -Result $testResultMarkdown
    return $unsupported.Count -eq 0
}
