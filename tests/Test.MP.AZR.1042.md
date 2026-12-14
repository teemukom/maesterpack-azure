Zone-redundant high availability keeps a standby replica of an Azure Database for PostgreSQL Flexible Server in another availability zone, with automatic failover if the primary zone fails. This custom test checks eligible servers and passes only when they use **zone-redundant** HA; same-zone HA and no HA fail. Servers that cannot use zone-redundant HA are reported as not eligible and are not counted: Burstable-tier servers, read replicas, and servers in regions without availability zones.

**Local custom check**

Related APRL recommendation: *Enable HA with zone redundancy*. The upstream query also flags Burstable servers and read replicas, which cannot use HA; this test excludes them.

Read replicas are identified by the server's replication role: any role other than `None`, `Primary` or `Source` is treated as a replica. This handling was designed from the values seen on primary servers, because no read replica was available for checking.

### Remediation action:

1. In the [Azure portal](https://portal.azure.com), open the PostgreSQL Flexible Server and select **High availability**.
2. Enable high availability and select **Zone redundant** as the mode.
3. Plan the change for a maintenance window, and check that the region and compute tier support zone-redundant HA.

#### Related links

- [High availability in Azure Database for PostgreSQL Flexible Server](https://learn.microsoft.com/en-us/azure/postgresql/flexible-server/concepts-high-availability)
- [APRL: PostgreSQL Flexible Server](https://azure.github.io/Azure-Proactive-Resiliency-Library-v2/azure-resources/DBforPostgreSQL/flexibleServers/)

<!--- Results --->

%TestResult%
