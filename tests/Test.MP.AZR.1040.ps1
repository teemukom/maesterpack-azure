function Test-MpAzure1040 {
    [MaesterTest(
        Id = 'MP.AZR.1040',
        Title = 'Deallocate VMs that are stopped but not deallocated',
        Product = 'Azure',
        Severity = 'Low',
        Service = 'Azure',
        Tag = ('Cost', 'Azure', 'CostOptimization')
    )]
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    return Test-MtVmStoppedNotDeallocated
}
