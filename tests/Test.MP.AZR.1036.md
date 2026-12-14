Unsupported Kubernetes versions can lose security fixes and vendor support. Keeping clusters within their support plan reduces exposure and leaves time for planned upgrades.

AKS clusters should run a Kubernetes minor version that is still supported for their support plan. This custom test reads, at run time, the Kubernetes versions currently available in each region that has clusters, so no version list is hard-coded. A cluster fails when its minor version is no longer available in its region, or when that minor version is available only with a different support plan, for example a cluster on the standard `KubernetesOfficial` plan running a version offered only with AKS Long Term Support. Clusters on a supported minor version with a newer patch available are reported as information only.

**Local custom check**

The test makes one Azure Resource Manager call per region that contains AKS clusters.

### Remediation action:

1. In the [Azure portal](https://portal.azure.com), open the AKS cluster and select **Cluster configuration**.
2. Upgrade the control plane and node pools to a supported Kubernetes version. Minor versions must be upgraded one at a time.
3. Alternatively, if the workload needs a longer support window, move the cluster to the Premium tier with AKS Long Term Support.
4. Configure an automatic upgrade channel and a planned maintenance window to keep clusters within support.

Using Azure CLI:
`az aks get-upgrades --resource-group <resource-group> --name <cluster>`
`az aks upgrade --resource-group <resource-group> --name <cluster> --kubernetes-version <version>`

#### Related links

- [Supported Kubernetes versions in AKS](https://learn.microsoft.com/en-us/azure/aks/supported-kubernetes-versions)
- [AKS Long Term Support](https://learn.microsoft.com/en-us/azure/aks/long-term-support)
- [Automatically upgrade an AKS cluster](https://learn.microsoft.com/en-us/azure/aks/auto-upgrade-cluster)

<!--- Results --->

%TestResult%
