<#
.SYNOPSIS
    Returns the Azure regions that support availability zones.

.DESCRIPTION
    Shared list for custom checks that only apply in zonal regions. The list matches the
    region filter used by the upstream APRL zone-redundancy queries; update it here when
    those queries change.

.PARAMETER AsKqlList
    Return the regions as a quoted, comma-separated string for use inside a KQL in~ () filter.

.EXAMPLE
    Get-MtAzureZonalRegion -AsKqlList
#>
function Get-MtAzureZonalRegion {
    [CmdletBinding()]
    [OutputType([string[]], [string])]
    param(
        [switch]$AsKqlList
    )

    $regions = @(
        'australiaeast', 'brazilsouth', 'canadacentral', 'centralindia', 'centralus', 'eastasia',
        'eastus', 'eastus2', 'francecentral', 'germanywestcentral', 'israelcentral', 'italynorth',
        'japaneast', 'japanwest', 'koreacentral', 'mexicocentral', 'newzealandnorth', 'northeurope',
        'norwayeast', 'polandcentral', 'qatarcentral', 'southafricanorth', 'southcentralus',
        'southeastasia', 'spaincentral', 'swedencentral', 'switzerlandnorth', 'uaenorth', 'uksouth',
        'westeurope', 'westus2', 'westus3', 'usgovvirginia', 'chinanorth3'
    )

    if ($AsKqlList) {
        return ($regions | ForEach-Object { "'$_'" }) -join ', '
    }

    return $regions
}
