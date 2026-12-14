<#
.SYNOPSIS
    Renders objects as a Markdown table with a row limit.

.DESCRIPTION
    Shared report formatting for custom checks. Shows at most MaxRows rows and appends a
    "+N more" line when rows are omitted, so reports stay short in large environments.
    Pipe characters and line breaks in values are escaped so they cannot break the table.

.PARAMETER Rows
    The objects to render.

.PARAMETER Columns
    Ordered dictionary of column header to property name.

.PARAMETER MaxRows
    Maximum number of rows to show. Defaults to 20.

.EXAMPLE
    ConvertTo-MtAzureMarkdownTable -Rows $vms -Columns ([ordered]@{ 'VM' = 'name'; 'State' = 'state' })
#>
function ConvertTo-MtAzureMarkdownTable {
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [object[]]$Rows,

        [Parameter(Mandatory)]
        [System.Collections.Specialized.OrderedDictionary]$Columns,

        [int]$MaxRows = 20
    )

    if ($Rows.Count -eq 0) {
        return ''
    }

    $headers = @($Columns.Keys)
    $properties = @($Columns.Values)

    $markdown = '| ' + ($headers -join ' | ') + " |`n"
    $markdown += '|' + (($headers | ForEach-Object { '---' }) -join '|') + "|`n"

    foreach ($row in ($Rows | Select-Object -First $MaxRows)) {
        $cells = foreach ($property in $properties) {
            $value = [string]$row.$property
            $value -replace '\|', '\|' -replace '\r?\n', ' '
        }
        $markdown += '| ' + ($cells -join ' | ') + " |`n"
    }

    if ($Rows.Count -gt $MaxRows) {
        $markdown += "`n+$($Rows.Count - $MaxRows) more not shown.`n"
    }

    return $markdown
}
