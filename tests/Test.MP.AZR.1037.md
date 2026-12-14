An expired TLS certificate makes an App Service site unreachable for clients that validate certificates. This custom test reads App Service certificate resources and fails when any certificate is expired or expires within 30 days. Certificates imported from Azure Key Vault are labelled **Key Vault** and still count toward the result.

**Local custom check**

### Remediation action:

1. In the [Azure portal](https://portal.azure.com), open the app that uses the certificate and select **Certificates**.
2. Renew or replace the certificate, then update the TLS/SSL bindings of the affected host names.
3. Delete certificates that are no longer bound to any host name.
4. Where possible, use App Service managed certificates or Key Vault certificates with automatic renewal.

#### Key Vault-backed certificates

Certificates labelled **Key Vault** are imported from Azure Key Vault. App Service copies the certificate from Key Vault and syncs newer versions periodically. An upcoming expiry usually means one of the following:

1. **The certificate in Key Vault has not been renewed.** Check the certificate in Key Vault. If auto-renewal is not configured, for example for a certificate from a non-integrated CA, renew or re-import it there.
2. **Key Vault has a newer version, but App Service has not synced it yet.** App Service picks up new versions automatically after a delay. To apply it now, open the app's **Certificates** blade, select the certificate and choose **Sync**.
3. **App Service cannot read the Key Vault.** If syncing fails, check that the App Service resource provider, or the app's managed identity, still has *get* permission on secrets (the **Key Vault Secrets User** role or an access policy), and that the Key Vault firewall allows access from trusted Microsoft services.
4. **The certificate is no longer needed.** If no host name uses it and the Key Vault secret is retired, delete the App Service certificate resource.

#### Related links

- [Add and manage TLS/SSL certificates in Azure App Service](https://learn.microsoft.com/en-us/azure/app-service/configure-ssl-certificate)
- [Import a certificate from Key Vault](https://learn.microsoft.com/en-us/azure/app-service/configure-ssl-certificate#import-a-certificate-from-key-vault)

<!--- Results --->

%TestResult%
