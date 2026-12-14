function Test-MpAzure1038 {
    [MaesterTest(
        Id = 'MP.AZR.1038',
        Title = 'Keep regional vCPU quota usage at or below 80 percent',
        Product = 'Azure',
        Severity = 'Medium',
        Service = 'Azure',
        Tag = ('Azure', 'OperationalExcellence', 'Compute')
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    return Test-MtComputeQuotaUsage
}
