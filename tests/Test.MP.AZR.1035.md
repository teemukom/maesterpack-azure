Service retirements can result in lost support, missing updates or service disruption. Reviewing advisories early gives teams time to assess affected workloads and plan migrations.

Azure announces service and feature retirements through Service Health. This custom test reads active retirement advisories for the subscriptions the identity can see and marks the result for investigation when any are found. Each advisory is reported once, with its Service Health tracking ID, the number of affected subscriptions and the latest advisory end date across those subscriptions. An advisory end date is not necessarily the retirement deadline and can be in the past even when the advisory is active. Check each notice for its deadline.

**Local custom check**

Service Health reports retirements per subscription, not per resource. As additional information, the report lists resources that Azure Advisor flags in its **Service upgrade and retirement** subcategory. That Advisor feed is in preview, may be incomplete, and never changes the test result.

### Remediation action:

1. In the [Azure portal](https://portal.azure.com), open **Service Health** and select **Health advisories**.
2. Find the retirement by its tracking ID and read the notice for the affected service, the retirement date and the recommended migration path.
3. Identify the affected resources in each listed subscription. Azure Advisor's **Service upgrade and retirement** recommendations can help, but may not list every resource.
4. Plan and complete the migration before the retirement date.
5. Configure Service Health alerts so future retirement notices reach the right owners.

#### Related links

- [Service Health overview](https://learn.microsoft.com/en-us/azure/service-health/service-health-overview)
- [Azure updates: retirements](https://azure.microsoft.com/en-us/updates/?updateType=retirements)
- [Azure Advisor reliability recommendations](https://learn.microsoft.com/en-us/azure/advisor/advisor-reference-reliability-recommendations)

<!--- Results --->

%TestResult%
