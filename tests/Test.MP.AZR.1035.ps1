function Test-MpAzure1035 {
    [MaesterTest(
        Id = 'MP.AZR.1035',
        Title = 'Review active Azure service retirement advisories',
        Product = 'Azure',
        Severity = 'High',
        Service = 'Azure',
        Tag = ('Azure', 'OperationalExcellence', 'Lifecycle')
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    return Test-MtAzureServiceRetirement
}
