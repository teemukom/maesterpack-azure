This check implements the APRL recommendation to associate a Network Security Group with eligible subnets. The upstream APRL entry marks this recommendation as automatable. Its query excludes dedicated Gateway, Azure Firewall, Firewall Management, and Route Server subnets. A pass means no findings within that query scope; it is not a workload-level WAF assessment.

NSGs provide subnet-level traffic filtering that can reduce unwanted network access. Their rules should be considered alongside other network controls.

The result detail below shows which resources were found non-compliant and links to the APRL `virtualNetworks` page for related remediation guidance.

### Remediation action:

Refer to the **Learn more** link in the result detail below. Each APRL recommendation includes:

1. A description of the risk
2. Recommended configuration or architecture change
3. Azure CLI / portal remediation steps where applicable

#### Related links

- [Azure Proactive Resiliency Library v2](https://azure.github.io/Azure-Proactive-Resiliency-Library-v2/)
- [Well-Architected Framework — Security pillar](https://learn.microsoft.com/en-us/azure/well-architected/security/)

<!--- Results --->

%TestResult%
