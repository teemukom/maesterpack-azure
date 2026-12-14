<#
.SYNOPSIS
    Formats a coverage figure as "x of y <subject> (z %)".

.DESCRIPTION
    Shared header text for coverage-style custom checks. The percentage is rounded down so a
    partially covered estate never shows as 100 %.

.PARAMETER Compliant
    Number of compliant items.

.PARAMETER Total
    Number of evaluated items.

.PARAMETER Subject
    Plural noun for the evaluated items, for example "VMs".

.EXAMPLE
    Get-MtAzureCoverageText -Compliant 284 -Total 610 -Subject 'VMs'
    Returns "284 of 610 VMs (46 %)".
#>
function Get-MtAzureCoverageText {
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [int]$Compliant,

        [Parameter(Mandatory)]
        [int]$Total,

        [Parameter(Mandatory)]
        [string]$Subject
    )

    $percent = if ($Total -gt 0) { [math]::Floor(100.0 * $Compliant / $Total) } else { 0 }
    if ($Compliant -eq $Total) {
        return "All $Total $Subject (100 %)"
    }

    return "$Compliant of $Total $Subject ($percent %)"
}
