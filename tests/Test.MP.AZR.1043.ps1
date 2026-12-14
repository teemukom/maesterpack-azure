function Test-MpAzure1043 {
    [MaesterTest(
        Id = 'MP.AZR.1043',
        Title = 'Use zone-redundant HA for MySQL Flexible Servers',
        Product = 'Azure',
        Severity = 'High',
        Service = 'Azure',
        Tag = ('Azure', 'Reliability', 'MySQL')
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    return Test-MtFlexibleServerZoneRedundantHa -Engine MySQL
}
