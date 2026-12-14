function Test-MpAzure1042 {
    [MaesterTest(
        Id = 'MP.AZR.1042',
        Title = 'Use zone-redundant HA for PostgreSQL Flexible Servers',
        Product = 'Azure',
        Severity = 'High',
        Service = 'Azure',
        Tag = ('Azure', 'Reliability', 'PostgreSQL')
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    return Test-MtFlexibleServerZoneRedundantHa -Engine PostgreSQL
}
