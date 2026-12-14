Immutability prevents operations that could delete or shorten the retention of recovery points, which protects backups against ransomware and malicious or accidental deletion. This custom test checks both Recovery Services vaults and Backup vaults. A vault passes when immutability is **Unlocked** or **Locked**, and fails when it is disabled or has never been configured. **Unlocked** immutability can still be turned off; locking it makes the setting permanent, so lock it only when retention requirements are settled.

**Local custom check**

### Remediation action:

1. In the [Azure portal](https://portal.azure.com), open the Recovery Services vault or Backup vault.
2. Select **Properties**, then **Immutable vault** under **Security Settings**.
3. Enable immutability.
4. When retention requirements are settled, consider locking immutability so it cannot be disabled.

#### Related links

- [Immutable vault for Azure Backup](https://learn.microsoft.com/en-us/azure/backup/backup-azure-immutable-vault-concept)
- [Manage immutable vault for Azure Backup](https://learn.microsoft.com/en-us/azure/backup/backup-azure-immutable-vault-how-to-manage)

<!--- Results --->

%TestResult%
