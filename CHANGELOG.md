## v1.1.1 - 2023-08-24

Added
- Add sleep time (20 minutes) option for KV module [Private DNS Synchronization](https://myapps.extranet.geodis.org/confluence/pages/viewpage.action?pageId=161941458) based on `wait_dns_synchronization` parameter (`false` by default)

Changed
- N/A

Fixed
- N/A
## v1.1.0 - 2023-07-25

Added
- N/A

Changed
- Increase Read TimeOut from 5m to 20m to manage [Private DNS Synchronisation](https://myapps.extranet.geodis.org/confluence/pages/viewpage.action?pageId=191627466) wich run every 15m

Fixed
- N/A

## v1.0.1 - 2023-05-02

Added
- N/A

Changed
- N/A

Fixed
- Erase reference to providers by deleting version.tf file to solve issue while using `for_each`, `count` and `depend_on` ([Terraform documention](https://developer.hashicorp.com/terraform/language/modules/develop/providers))

## v1.0.0 - 2023-03-10

Added
- Init module key_vault module
- Create keyVault Standard
- Manage Private Endpoint if private requested
- Add automatically tag `Infra_As_Code` = `Terraform`
- Ignore Changes on tag `Application_Code`, `Application_Name`, `Created_By`, `Environment`, `Owner`, `Supported_By`, `Creation_Date`

Changed
- N/A

Fixed
- N/A
