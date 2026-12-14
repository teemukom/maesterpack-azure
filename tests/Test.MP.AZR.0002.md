This check evaluates one automated **Azure Proactive Resiliency Library v2 (APRL)** recommendation. APRL recommendations relate to Well-Architected Framework guidance, but this test evaluates only the resource condition covered by its Azure Resource Graph query. A pass means no non-compliant resources were found within that query's scope; it is not a workload-level WAF assessment.

Placing VMs in availability zones allows workloads designed with multiple instances to distribute them across separate failure domains. A zonal VM alone does not provide high availability.

The result detail below shows which resources were found non-compliant and links to the APRL recommendation page for remediation guidance.

### Remediation action:

Refer to the **Learn more** link in the result detail below. Each APRL recommendation includes:

1. A description of the risk
2. Recommended configuration or architecture change
3. Azure CLI / portal remediation steps where applicable

#### Related links

- [Azure Proactive Resiliency Library v2](https://azure.github.io/Azure-Proactive-Resiliency-Library-v2/)
- [Well-Architected Framework — Reliability pillar](https://learn.microsoft.com/en-us/azure/well-architected/reliability/)

<!--- Results --->

%TestResult%
