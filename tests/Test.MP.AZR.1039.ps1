function Test-MpAzure1039 {
    [MaesterTest(
        Id = 'MP.AZR.1039',
        Title = 'Enable immutability on backup vaults',
        Product = 'Azure',
        Severity = 'Medium',
        Service = 'Azure',
        Tag = ('Azure', 'Security', 'Backup')
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    return Test-MtBackupVaultImmutability
}
