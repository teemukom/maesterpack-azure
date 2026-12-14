function Test-MpAzure1036 {
    [MaesterTest(
        Id = 'MP.AZR.1036',
        Title = 'Run AKS clusters on a supported Kubernetes version',
        Product = 'Azure',
        Severity = 'High',
        Service = 'Azure',
        Tag = ('Azure', 'OperationalExcellence', 'AKS')
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    return Test-MtAksSupportedKubernetesVersion
}
