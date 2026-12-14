function Test-MpAzure1041 {
    [MaesterTest(
        Id = 'MP.AZR.1041',
        Title = 'Protect virtual machines with Azure Backup',
        Product = 'Azure',
        Severity = 'High',
        Service = 'Azure',
        Tag = ('Azure', 'Reliability', 'Backup')
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    return Test-MtVmAzureBackupProtection
}
