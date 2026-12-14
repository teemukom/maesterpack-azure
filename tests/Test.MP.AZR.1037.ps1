function Test-MpAzure1037 {
    [MaesterTest(
        Id = 'MP.AZR.1037',
        Title = 'Renew App Service certificates before they expire',
        Product = 'Azure',
        Severity = 'High',
        Service = 'Azure',
        Tag = ('Azure', 'OperationalExcellence', 'AppService')
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    return Test-MtAppServiceCertificateExpiry
}
