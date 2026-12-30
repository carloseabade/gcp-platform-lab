# GCP Platform Lab

This repo is a lab intended to serve as a practical study material for GCP.

Tools:

-   [floci-gcp](https://github.com/floci-io/floci-gcp) for emulating all GCP services, and run it locally.
-   [opentofu](https://github.com/opentofu/opentofu) for building all my gcp infrastructure as code.

# Docker image for floci-gcp

I build the image from main branch on floci-gcp repo

```bash
$ git clone https://github.com/floci-io/floci-gcp.git
$ cd floci-gcp
$ docker build -f docker/Dockerfile -t floci-gcp:main .
```

# Starting and stopping floci-gcp

```bash
$ source start-floci
[+] up 2/2
 ✔ Network floci_default Created
 ✔ Container floci-gcp   Started
```

> By sourcing this file, it will spin up floci-gcp docker compose using floci-gcp:main image, and it will load the necessary env vars for you gcloud cli and tofu/terraform to work against floci-gcp container

To check if floci-gcp is up and running, run the following command:

```bash
$ curl -sf http://localhost:4588/health | jq
{
  "status": "UP",
  "cloud": "gcp",
  "services": {
    "datastore": "running",
    "sts": "running",
    "logging": "running",
    "bigtable": "running",
    "cloudbilling": "running",
    "monitoring": "running",
    "bigquery": "running",
    "pubsub": "running",
    "cloudftp": "running",
    "gke": "running",
    "scheduler": "running",
    "eventarc": "running",
    "iam": "running",
    "resourcemanager": "running",
    "firestore": "running",
    "firebaseauth": "running",
    "secretmanager": "running",
    "iamcredentials": "running",
    "clouddns": "running",
    "cloudfunctions": "running",
    "kms": "running",
    "cloudtasks": "running",
    "serviceusage": "running",
    "cloudsql": "running",
    "billingbudgets": "running",
    "kafka": "running",
    "gcs": "running",
    "cloudrun": "running",
    "compute": "running"
  },
  "version": "latest"
}
```

To stop, simply

```bash
$ source stop-floci
[+] down 2/2
 ✔ Container floci-gcp   Removed
 ✔ Network floci_default Removed
```

# Custom endpoint to make tofu/terraform work

To get these values I ran the following commands:

```bash
$ git clone --depth 1 --branch v8.8.1 https://github.com/opentofu/terraform-provider-google.git
$ cd terraform-provider-google
$ rg -l 'var Product = registry.Product' google/services \
  | while read -r file; do
      service=$(basename "$(dirname "$file")")

      base_url=$(sed -nE 's/^[[:space:]]*BaseUrl:[[:space:]]*"([^"]+)".*/\1/p' "$file")
      custom_field=$(sed -nE 's/^[[:space:]]*CustomEndpointField:[[:space:]]*"([^"]+)".*/\1/p' "$file")
      custom_env=$(sed -nE 's/^[[:space:]]*CustomEndpointEnvVar:[[:space:]]*"([^"]+)".*/\1/p' "$file")

      printf '%-30s %-65s %-40s %s\n' \
        "$service" "$base_url" "$custom_field" "$custom_env"
    done | sort
```

If you want to set via env var, use the first column as the env var name and the second column as the env var value:

```bash
export GOOGLE_COMPUTE_CUSTOM_ENDPOINT=http://localhost:4588/compute/v1/
```

If you want to set via provider property, use se third column as the property name and the second column as the value:

```tf
provider "google" {
  project = "floci-local"
  region  = "us-central1"
  zone    = "us-central1-a"

  compute_custom_endpoint = "http://localhost:4588/compute/v1/"
}
```

Fourth and fifth columns are there just for reference.

| env_var_name                                      | custom_endpoint                             | property_name                              | service                  | official_endpoint                                            |
| ------------------------------------------------- | ------------------------------------------- | ------------------------------------------ | ------------------------ | ------------------------------------------------------------ |
| GOOGLE_ACCESS_APPROVAL_CUSTOM_ENDPOINT            | http://localhost:4588/v1/                   | access_approval_custom_endpoint            | accessapproval           | https://accessapproval.googleapis.com/v1/                    |
| GOOGLE_ACCESS_CONTEXT_MANAGER_CUSTOM_ENDPOINT     | http://localhost:4588/v1/                   | access_context_manager_custom_endpoint     | accesscontextmanager     | https://accesscontextmanager.googleapis.com/v1/              |
| GOOGLE_ACTIVE_DIRECTORY_CUSTOM_ENDPOINT           | http://localhost:4588/v1/                   | active_directory_custom_endpoint           | activedirectory          | https://managedidentities.googleapis.com/v1/                 |
| GOOGLE_AGENTIC_APPLICATIONS_CUSTOM_ENDPOINT       | http://localhost:4588/v1/                   | agentic_applications_custom_endpoint       | agenticapplications      | https://agenticapplications.googleapis.com/v1/               |
| GOOGLE_AGENT_IDENTITY_CUSTOM_ENDPOINT             | http://localhost:4588/v1/                   | agent_identity_custom_endpoint             | agentidentity            | https://agentidentity.googleapis.com/v1/                     |
| GOOGLE_AGENT_REGISTRY_CUSTOM_ENDPOINT             | http://localhost:4588/v1/                   | agent_registry_custom_endpoint             | agentregistry            | https://agentregistry.googleapis.com/v1/                     |
| GOOGLE_ALLOYDB_CUSTOM_ENDPOINT                    | http://localhost:4588/v1/                   | alloydb_custom_endpoint                    | alloydb                  | https://alloydb.googleapis.com/v1/                           |
| GOOGLE_APIGEE_CUSTOM_ENDPOINT                     | http://localhost:4588/v1/                   | apigee_custom_endpoint                     | apigee                   | https://apigee.googleapis.com/v1/                            |
| GOOGLE_APIHUB_CUSTOM_ENDPOINT                     | http://localhost:4588/v1/                   | apihub_custom_endpoint                     | apihub                   | https://apihub.googleapis.com/v1/                            |
| GOOGLE_APIKEYS_CUSTOM_ENDPOINT                    | http://localhost:4588/v2/                   | apikeys_custom_endpoint                    | apikeys                  | https://apikeys.googleapis.com/v2/                           |
| GOOGLE_APP_ENGINE_CUSTOM_ENDPOINT                 | http://localhost:4588/v1/                   | app_engine_custom_endpoint                 | appengine                | https://appengine.googleapis.com/v1/                         |
| GOOGLE_APPHUB_CUSTOM_ENDPOINT                     | http://localhost:4588/v1/                   | apphub_custom_endpoint                     | apphub                   | https://apphub.googleapis.com/v1/                            |
| GOOGLE_ARTIFACT_REGISTRY_CUSTOM_ENDPOINT          | http://localhost:4588/v1/                   | artifact_registry_custom_endpoint          | artifactregistry         | https://artifactregistry.googleapis.com/v1/                  |
| GOOGLE_ASSURED_WORKLOADS_CUSTOM_ENDPOINT          | http://localhost:4588/v1/                   | assured_workloads_custom_endpoint          | assuredworkloads         | https://{{location}}-assuredworkloads.googleapis.com/v1/     |
| GOOGLE_BACKUP_DR_CUSTOM_ENDPOINT                  | http://localhost:4588/v1/                   | backup_dr_custom_endpoint                  | backupdr                 | https://backupdr.googleapis.com/v1/                          |
| GOOGLE_BEYONDCORP_CUSTOM_ENDPOINT                 | http://localhost:4588/v1/                   | beyondcorp_custom_endpoint                 | beyondcorp               | https://beyondcorp.googleapis.com/v1/                        |
| GOOGLE_BIGLAKE_HIVE_CUSTOM_ENDPOINT               | http://localhost:4588/                      | biglake_hive_custom_endpoint               | biglakehive              | https://biglake.googleapis.com/                              |
| GOOGLE_BIGLAKE_CUSTOM_ENDPOINT                    | http://localhost:4588/v1/                   | biglake_custom_endpoint                    | biglake                  | https://biglake.googleapis.com/v1/                           |
| GOOGLE_BIGLAKE_ICEBERG_CUSTOM_ENDPOINT            | http://localhost:4588/                      | biglake_iceberg_custom_endpoint            | biglakeiceberg           | https://biglake.googleapis.com/                              |
| GOOGLE_BIGQUERY_ANALYTICS_HUB_CUSTOM_ENDPOINT     | http://localhost:4588/v1/                   | bigquery_analytics_hub_custom_endpoint     | bigqueryanalyticshub     | https://analyticshub.googleapis.com/v1/                      |
| GOOGLE_BIGQUERY_CONNECTION_CUSTOM_ENDPOINT        | http://localhost:4588/v1/                   | bigquery_connection_custom_endpoint        | bigqueryconnection       | https://bigqueryconnection.googleapis.com/v1/                |
| GOOGLE_BIGQUERY_DATAPOLICY_CUSTOM_ENDPOINT        | http://localhost:4588/v1/                   | bigquery_datapolicy_custom_endpoint        | bigquerydatapolicy       | https://bigquerydatapolicy.googleapis.com/v1/                |
| GOOGLE_BIGQUERY_DATAPOLICYV2_CUSTOM_ENDPOINT      | http://localhost:4588/v2/                   | bigquery_datapolicyv2_custom_endpoint      | bigquerydatapolicyv2     | https://bigquerydatapolicy.googleapis.com/v2/                |
| GOOGLE_BIGQUERY_DATA_TRANSFER_CUSTOM_ENDPOINT     | http://localhost:4588/v1/                   | bigquery_data_transfer_custom_endpoint     | bigquerydatatransfer     | https://bigquerydatatransfer.googleapis.com/v1/              |
| GOOGLE_BIG_QUERY_CUSTOM_ENDPOINT                  | http://localhost:4588/bigquery/v2/          | big_query_custom_endpoint                  | bigquery                 | https://bigquery.googleapis.com/bigquery/v2/                 |
| GOOGLE_BIGQUERY_RESERVATION_CUSTOM_ENDPOINT       | http://localhost:4588/v1/                   | bigquery_reservation_custom_endpoint       | bigqueryreservation      | https://bigqueryreservation.googleapis.com/v1/               |
| GOOGLE_BIGTABLE_CUSTOM_ENDPOINT                   | http://localhost:4588/v2/                   | bigtable_custom_endpoint                   | bigtable                 | https://bigtableadmin.googleapis.com/v2/                     |
| GOOGLE_BILLING_BUDGETS_CUSTOM_ENDPOINT            | http://localhost:4588/v1/                   | billing_budgets_custom_endpoint            | billingbudgets           | https://billingbudgets.googleapis.com/v1/                    |
| GOOGLE_BINARY_AUTHORIZATION_CUSTOM_ENDPOINT       | http://localhost:4588/v1/                   | binary_authorization_custom_endpoint       | binaryauthorization      | https://binaryauthorization.googleapis.com/v1/               |
| GOOGLE_BLOCKCHAIN_NODE_ENGINE_CUSTOM_ENDPOINT     | http://localhost:4588/v1/                   | blockchain_node_engine_custom_endpoint     | blockchainnodeengine     | https://blockchainnodeengine.googleapis.com/v1/              |
| GOOGLE_CERTIFICATE_MANAGER_CUSTOM_ENDPOINT        | http://localhost:4588/v1/                   | certificate_manager_custom_endpoint        | certificatemanager       | https://certificatemanager.googleapis.com/v1/                |
| GOOGLE_CES_CUSTOM_ENDPOINT                        | http://localhost:4588/v1/                   | ces_custom_endpoint                        | ces                      | https://ces.googleapis.com/v1/                               |
| GOOGLE_CHRONICLE_CUSTOM_ENDPOINT                  | http://localhost:4588/v1/                   | chronicle_custom_endpoint                  | chronicle                | https://{{location}}-chronicle.googleapis.com/v1/            |
| GOOGLE_CLOUD_ASSET_CUSTOM_ENDPOINT                | http://localhost:4588/v1/                   | cloud_asset_custom_endpoint                | cloudasset               | https://cloudasset.googleapis.com/v1/                        |
| GOOGLE_CLOUD_BILLING_CUSTOM_ENDPOINT              | http://localhost:4588/v1/                   | cloud_billing_custom_endpoint              | cloudbilling             | https://cloudbilling.googleapis.com/v1/                      |
| GOOGLE_CLOUD_BUILD_CUSTOM_ENDPOINT                | http://localhost:4588/v1/                   | cloud_build_custom_endpoint                | cloudbuild               | https://cloudbuild.googleapis.com/v1/                        |
| GOOGLE_CLOUDBUILDV2_CUSTOM_ENDPOINT               | http://localhost:4588/v2/                   | cloudbuildv2_custom_endpoint               | cloudbuildv2             | https://cloudbuild.googleapis.com/v2/                        |
| GOOGLE_CLOUDDEPLOY_CUSTOM_ENDPOINT                | http://localhost:4588/v1/                   | clouddeploy_custom_endpoint                | clouddeploy              | https://clouddeploy.googleapis.com/v1/                       |
| GOOGLE_CLOUDDOMAINS_CUSTOM_ENDPOINT               | http://localhost:4588/v1/                   | clouddomains_custom_endpoint               | clouddomains             | https://domains.googleapis.com/v1/                           |
| GOOGLE_CLOUDFUNCTIONS2_CUSTOM_ENDPOINT            | http://localhost:4588/v2/                   | cloudfunctions2_custom_endpoint            | cloudfunctions2          | https://cloudfunctions.googleapis.com/v2/                    |
| GOOGLE_CLOUD_FUNCTIONS_CUSTOM_ENDPOINT            | http://localhost:4588/v1/                   | cloud_functions_custom_endpoint            | cloudfunctions           | https://cloudfunctions.googleapis.com/v1/                    |
| GOOGLE_CLOUD_IDENTITY_CUSTOM_ENDPOINT             | http://localhost:4588/v1/                   | cloud_identity_custom_endpoint             | cloudidentity            | https://cloudidentity.googleapis.com/v1/                     |
| GOOGLE_CLOUD_IDS_CUSTOM_ENDPOINT                  | http://localhost:4588/v1/                   | cloud_ids_custom_endpoint                  | cloudids                 | https://ids.googleapis.com/v1/                               |
| GOOGLE_CLOUD_QUOTAS_CUSTOM_ENDPOINT               | http://localhost:4588/v1/                   | cloud_quotas_custom_endpoint               | cloudquotas              | https://cloudquotas.googleapis.com/v1/                       |
| GOOGLE_CLOUD_RUN_CUSTOM_ENDPOINT                  | http://localhost:4588/                      | cloud_run_custom_endpoint                  | cloudrun                 | https://{{location}}-run.googleapis.com/                     |
| GOOGLE_CLOUD_RUN_V2_CUSTOM_ENDPOINT               | http://localhost:4588/v2/                   | cloud_run_v2_custom_endpoint               | cloudrunv2               | https://run.googleapis.com/v2/                               |
| GOOGLE_CLOUD_SCHEDULER_CUSTOM_ENDPOINT            | http://localhost:4588/v1/                   | cloud_scheduler_custom_endpoint            | cloudscheduler           | https://cloudscheduler.googleapis.com/v1/                    |
| GOOGLE_CLOUD_SECURITY_COMPLIANCE_CUSTOM_ENDPOINT  | http://localhost:4588/v1/                   | cloud_security_compliance_custom_endpoint  | cloudsecuritycompliance  | https://cloudsecuritycompliance.googleapis.com/v1/           |
| GOOGLE_CLOUD_SUPPORT_CUSTOM_ENDPOINT              | http://localhost:4588/v2/                   | cloud_support_custom_endpoint              | cloudsupport             | https://cloudsupport.googleapis.com/v2/                      |
| GOOGLE_CLOUD_TASKS_CUSTOM_ENDPOINT                | http://localhost:4588/v2/                   | cloud_tasks_custom_endpoint                | cloudtasks               | https://cloudtasks.googleapis.com/v2/                        |
| GOOGLE_COLAB_CUSTOM_ENDPOINT                      | http://localhost:4588/v1/                   | colab_custom_endpoint                      | colab                    | https://{{location}}-aiplatform.googleapis.com/v1/           |
| GOOGLE_COMPOSER_CUSTOM_ENDPOINT                   | http://localhost:4588/v1/                   | composer_custom_endpoint                   | composer                 | https://composer.googleapis.com/v1/                          |
| GOOGLE_COMPUTE_CUSTOM_ENDPOINT                    | http://localhost:4588/compute/v1/           | compute_custom_endpoint                    | compute                  | https://compute.googleapis.com/compute/v1/                   |
| GOOGLE_CONFIG_CUSTOM_ENDPOINT                     | http://localhost:4588/v1/                   | config_custom_endpoint                     | config                   | https://config.googleapis.com/v1/                            |
| GOOGLE_CONTACT_CENTER_INSIGHTS_CUSTOM_ENDPOINT    | http://localhost:4588/v1/                   | contact_center_insights_custom_endpoint    | contactcenterinsights    | https://contactcenterinsights.googleapis.com/v1/             |
| GOOGLE_CONTAINER_ANALYSIS_CUSTOM_ENDPOINT         | http://localhost:4588/v1/                   | container_analysis_custom_endpoint         | containeranalysis        | https://containeranalysis.googleapis.com/v1/                 |
| GOOGLE_CONTAINER_ATTACHED_CUSTOM_ENDPOINT         | http://localhost:4588/v1/                   | container_attached_custom_endpoint         | containerattached        | https://{{location}}-gkemulticloud.googleapis.com/v1/        |
| GOOGLE_CONTAINER_AWS_CUSTOM_ENDPOINT              | http://localhost:4588/v1/                   | container_aws_custom_endpoint              | containeraws             | https://{{location}}-gkemulticloud.googleapis.com/v1/        |
| GOOGLE_CONTAINER_AZURE_CUSTOM_ENDPOINT            | http://localhost:4588/v1/                   | container_azure_custom_endpoint            | containerazure           | https://{{location}}-gkemulticloud.googleapis.com/v1/        |
| GOOGLE_CONTAINER_CUSTOM_ENDPOINT                  | http://localhost:4588/v1/                   | container_custom_endpoint                  | container                | https://container.googleapis.com/v1/                         |
| GOOGLE_DATABASE_MIGRATION_SERVICE_CUSTOM_ENDPOINT | http://localhost:4588/v1/                   | database_migration_service_custom_endpoint | databasemigrationservice | https://datamigration.googleapis.com/v1/                     |
| GOOGLE_DATA_CATALOG_CUSTOM_ENDPOINT               | http://localhost:4588/v1/                   | data_catalog_custom_endpoint               | datacatalog              | https://datacatalog.googleapis.com/v1/                       |
| GOOGLE_DATAFLOW_CUSTOM_ENDPOINT                   | http://localhost:4588/v1b3/                 | dataflow_custom_endpoint                   | dataflow                 | https://dataflow.googleapis.com/v1b3/                        |
| GOOGLE_DATAFORM_CUSTOM_ENDPOINT                   | http://localhost:4588/v1/                   | dataform_custom_endpoint                   | dataform                 | https://dataform.googleapis.com/v1/                          |
| GOOGLE_DATA_FUSION_CUSTOM_ENDPOINT                | http://localhost:4588/v1/                   | data_fusion_custom_endpoint                | datafusion               | https://datafusion.googleapis.com/v1/                        |
| GOOGLE_DATA_LINEAGE_CUSTOM_ENDPOINT               | http://localhost:4588/v1/                   | data_lineage_custom_endpoint               | datalineage              | https://datalineage.googleapis.com/v1/                       |
| GOOGLE_DATA_LOSS_PREVENTION_CUSTOM_ENDPOINT       | http://localhost:4588/v2/                   | data_loss_prevention_custom_endpoint       | datalossprevention       | https://dlp.googleapis.com/v2/                               |
| GOOGLE_DATA_PIPELINE_CUSTOM_ENDPOINT              | http://localhost:4588/v1/                   | data_pipeline_custom_endpoint              | datapipeline             | https://datapipelines.googleapis.com/v1/                     |
| GOOGLE_DATAPLEX_CUSTOM_ENDPOINT                   | http://localhost:4588/v1/                   | dataplex_custom_endpoint                   | dataplex                 | https://dataplex.googleapis.com/v1/                          |
| GOOGLE_DATAPROC_GDC_CUSTOM_ENDPOINT               | http://localhost:4588/v1/                   | dataproc_gdc_custom_endpoint               | dataprocgdc              | https://dataprocgdc.googleapis.com/v1/                       |
| GOOGLE_DATAPROC_CUSTOM_ENDPOINT                   | http://localhost:4588/v1/                   | dataproc_custom_endpoint                   | dataproc                 | https://dataproc.googleapis.com/v1/                          |
| GOOGLE_DATAPROC_METASTORE_CUSTOM_ENDPOINT         | http://localhost:4588/v1/                   | dataproc_metastore_custom_endpoint         | dataprocmetastore        | https://metastore.googleapis.com/v1/                         |
| GOOGLE_DATASTREAM_CUSTOM_ENDPOINT                 | http://localhost:4588/v1/                   | datastream_custom_endpoint                 | datastream               | https://datastream.googleapis.com/v1/                        |
| GOOGLE_DEPLOYMENT_MANAGER_CUSTOM_ENDPOINT         | http://localhost:4588/deploymentmanager/v2/ | deployment_manager_custom_endpoint         | deploymentmanager        | https://www.googleapis.com/deploymentmanager/v2/             |
| GOOGLE_DEVELOPER_CONNECT_CUSTOM_ENDPOINT          | http://localhost:4588/v1/                   | developer_connect_custom_endpoint          | developerconnect         | https://developerconnect.googleapis.com/v1/                  |
| GOOGLE_DIALOGFLOW_CX_CUSTOM_ENDPOINT              | http://localhost:4588/v3/                   | dialogflow_cx_custom_endpoint              | dialogflowcx             | https://{{location}}-dialogflow.googleapis.com/v3/           |
| GOOGLE_DIALOGFLOW_CUSTOM_ENDPOINT                 | http://localhost:4588/v2/                   | dialogflow_custom_endpoint                 | dialogflow               | https://dialogflow.googleapis.com/v2/                        |
| GOOGLE_DISCOVERY_ENGINE_CUSTOM_ENDPOINT           | http://localhost:4588/v1/                   | discovery_engine_custom_endpoint           | discoveryengine          | https://{{location}}-discoveryengine.googleapis.com/v1/      |
| GOOGLE_DNS_CUSTOM_ENDPOINT                        | http://localhost:4588/dns/v1/               | dns_custom_endpoint                        | dns                      | https://dns.googleapis.com/dns/v1/                           |
| GOOGLE_DOCUMENT_AI_CUSTOM_ENDPOINT                | http://localhost:4588/v1/                   | document_ai_custom_endpoint                | documentai               | https://{{location}}-documentai.googleapis.com/v1/           |
| GOOGLE_DOCUMENT_AI_WAREHOUSE_CUSTOM_ENDPOINT      | http://localhost:4588/v1/                   | document_ai_warehouse_custom_endpoint      | documentaiwarehouse      | https://contentwarehouse.googleapis.com/v1/                  |
| GOOGLE_EDGECONTAINER_CUSTOM_ENDPOINT              | http://localhost:4588/v1/                   | edgecontainer_custom_endpoint              | edgecontainer            | https://edgecontainer.googleapis.com/v1/                     |
| GOOGLE_EDGENETWORK_CUSTOM_ENDPOINT                | http://localhost:4588/v1/                   | edgenetwork_custom_endpoint                | edgenetwork              | https://edgenetwork.googleapis.com/v1/                       |
| GOOGLE_ESSENTIAL_CONTACTS_CUSTOM_ENDPOINT         | http://localhost:4588/v1/                   | essential_contacts_custom_endpoint         | essentialcontacts        | https://essentialcontacts.googleapis.com/v1/                 |
| GOOGLE_EVENTARC_CUSTOM_ENDPOINT                   | http://localhost:4588/v1/                   | eventarc_custom_endpoint                   | eventarc                 | https://eventarc.googleapis.com/v1/                          |
| GOOGLE_FILESTORE_CUSTOM_ENDPOINT                  | http://localhost:4588/v1/                   | filestore_custom_endpoint                  | filestore                | https://file.googleapis.com/v1/                              |
| GOOGLE_FIREBASE_APP_CHECK_CUSTOM_ENDPOINT         | http://localhost:4588/v1/                   | firebase_app_check_custom_endpoint         | firebaseappcheck         | https://firebaseappcheck.googleapis.com/v1/                  |
| GOOGLE_FIREBASE_APP_HOSTING_CUSTOM_ENDPOINT       | http://localhost:4588/v1/                   | firebase_app_hosting_custom_endpoint       | firebaseapphosting       | https://firebaseapphosting.googleapis.com/v1/                |
| GOOGLE_FIREBASE_DATA_CONNECT_CUSTOM_ENDPOINT      | http://localhost:4588/v1/                   | firebase_data_connect_custom_endpoint      | firebasedataconnect      | https://firebasedataconnect.googleapis.com/v1/               |
| GOOGLE_FIREBASE_REMOTE_CONFIG_CUSTOM_ENDPOINT     | http://localhost:4588/v1/                   | firebase_remote_config_custom_endpoint     | firebaseremoteconfig     | https://firebaseremoteconfig.googleapis.com/v1/              |
| GOOGLE_FIREBASERULES_CUSTOM_ENDPOINT              | http://localhost:4588/v1/                   | firebaserules_custom_endpoint              | firebaserules            | https://firebaserules.googleapis.com/v1/                     |
| GOOGLE_FIRESTORE_CUSTOM_ENDPOINT                  | http://localhost:4588/v1/                   | firestore_custom_endpoint                  | firestore                | https://firestore.googleapis.com/v1/                         |
| GOOGLE_GEMINI_DATA_ANALYTICS_CUSTOM_ENDPOINT      | http://localhost:4588/v1/                   | gemini_data_analytics_custom_endpoint      | geminidataanalytics      | https://geminidataanalytics.googleapis.com/v1/               |
| GOOGLE_GEMINI_CUSTOM_ENDPOINT                     | http://localhost:4588/v1/                   | gemini_custom_endpoint                     | gemini                   | https://cloudaicompanion.googleapis.com/v1/                  |
| GOOGLE_GKE_BACKUP_CUSTOM_ENDPOINT                 | http://localhost:4588/v1/                   | gke_backup_custom_endpoint                 | gkebackup                | https://gkebackup.googleapis.com/v1/                         |
| GOOGLE_GKE_HUB2_CUSTOM_ENDPOINT                   | http://localhost:4588/v1/                   | gke_hub2_custom_endpoint                   | gkehub2                  | https://gkehub.googleapis.com/v1/                            |
| GOOGLE_GKE_HUB_CUSTOM_ENDPOINT                    | http://localhost:4588/v1/                   | gke_hub_custom_endpoint                    | gkehub                   | https://gkehub.googleapis.com/v1/                            |
| GOOGLE_GKEONPREM_CUSTOM_ENDPOINT                  | http://localhost:4588/v1/                   | gkeonprem_custom_endpoint                  | gkeonprem                | https://gkeonprem.googleapis.com/v1/                         |
| GOOGLE_HEALTHCARE_CUSTOM_ENDPOINT                 | http://localhost:4588/v1/                   | healthcare_custom_endpoint                 | healthcare               | https://healthcare.googleapis.com/v1/                        |
| GOOGLE_HYPERCOMPUTECLUSTER_CUSTOM_ENDPOINT        | http://localhost:4588/v1/                   | hypercomputecluster_custom_endpoint        | hypercomputecluster      | https://hypercomputecluster.googleapis.com/v1/               |
| GOOGLE_IAM2_CUSTOM_ENDPOINT                       | http://localhost:4588/v2/                   | iam2_custom_endpoint                       | iam2                     | https://iam.googleapis.com/v2/                               |
| GOOGLE_IAM3_CUSTOM_ENDPOINT                       | http://localhost:4588/v3/                   | iam3_custom_endpoint                       | iam3                     | https://iam.googleapis.com/v3/                               |
| GOOGLE_IAM_BETA_CUSTOM_ENDPOINT                   | http://localhost:4588/v1/                   | iam_beta_custom_endpoint                   | iambeta                  | https://iam.googleapis.com/v1/                               |
| GOOGLE_IAM_CREDENTIALS_CUSTOM_ENDPOINT            | http://localhost:4588/v1/                   | iam_credentials_custom_endpoint            | iamcredentials           | https://iamcredentials.googleapis.com/v1/                    |
| GOOGLE_IAM_WORKFORCE_POOL_CUSTOM_ENDPOINT         | http://localhost:4588/v1/                   | iam_workforce_pool_custom_endpoint         | iamworkforcepool         | https://iam.googleapis.com/v1/                               |
| GOOGLE_IAP_CUSTOM_ENDPOINT                        | http://localhost:4588/v1/                   | iap_custom_endpoint                        | iap                      | https://iap.googleapis.com/v1/                               |
| GOOGLE_IDENTITY_PLATFORM_CUSTOM_ENDPOINT          | http://localhost:4588/v2/                   | identity_platform_custom_endpoint          | identityplatform         | https://identitytoolkit.googleapis.com/v2/                   |
| GOOGLE_INTEGRATION_CONNECTORS_CUSTOM_ENDPOINT     | http://localhost:4588/v1/                   | integration_connectors_custom_endpoint     | integrationconnectors    | https://connectors.googleapis.com/v1/                        |
| GOOGLE_INTEGRATIONS_CUSTOM_ENDPOINT               | http://localhost:4588/v1/                   | integrations_custom_endpoint               | integrations             | https://integrations.googleapis.com/v1/                      |
| GOOGLE_KMS_CUSTOM_ENDPOINT                        | http://localhost:4588/v1/                   | kms_custom_endpoint                        | kms                      | https://cloudkms.googleapis.com/v1/                          |
| GOOGLE_LICENSE_MANAGER_CUSTOM_ENDPOINT            | http://localhost:4588/v1/                   | license_manager_custom_endpoint            | licensemanager           | https://licensemanager.googleapis.com/v1/                    |
| GOOGLE_LOGGING_CUSTOM_ENDPOINT                    | http://localhost:4588/v2/                   | logging_custom_endpoint                    | logging                  | https://logging.googleapis.com/v2/                           |
| GOOGLE_LOOKER_CUSTOM_ENDPOINT                     | http://localhost:4588/v1/                   | looker_custom_endpoint                     | looker                   | https://looker.googleapis.com/v1/                            |
| GOOGLE_LUSTRE_CUSTOM_ENDPOINT                     | http://localhost:4588/v1/                   | lustre_custom_endpoint                     | lustre                   | https://lustre.googleapis.com/v1/                            |
| GOOGLE_MANAGED_KAFKA_CUSTOM_ENDPOINT              | http://localhost:4588/v1/                   | managed_kafka_custom_endpoint              | managedkafka             | https://managedkafka.googleapis.com/v1/                      |
| GOOGLE_MEMCACHE_CUSTOM_ENDPOINT                   | http://localhost:4588/v1/                   | memcache_custom_endpoint                   | memcache                 | https://memcache.googleapis.com/v1/                          |
| GOOGLE_MEMORYSTORE_CUSTOM_ENDPOINT                | http://localhost:4588/v1/                   | memorystore_custom_endpoint                | memorystore              | https://memorystore.googleapis.com/v1/                       |
| GOOGLE_MIGRATION_CENTER_CUSTOM_ENDPOINT           | http://localhost:4588/v1/                   | migration_center_custom_endpoint           | migrationcenter          | https://migrationcenter.googleapis.com/v1/                   |
| GOOGLE_MODEL_ARMOR_GLOBAL_CUSTOM_ENDPOINT         | http://localhost:4588/v1/                   | model_armor_global_custom_endpoint         | modelarmorglobal         | https://modelarmor.googleapis.com/v1/                        |
| GOOGLE_MODEL_ARMOR_CUSTOM_ENDPOINT                | http://localhost:4588/v1/                   | model_armor_custom_endpoint                | modelarmor               | https://modelarmor.{{location}}.rep.googleapis.com/v1/       |
| GOOGLE_MONITORING_CUSTOM_ENDPOINT                 | http://localhost:4588/                      | monitoring_custom_endpoint                 | monitoring               | https://monitoring.googleapis.com/                           |
| GOOGLE_NETAPP_CUSTOM_ENDPOINT                     | http://localhost:4588/v1/                   | netapp_custom_endpoint                     | netapp                   | https://netapp.googleapis.com/v1/                            |
| GOOGLE_NETWORK_CONNECTIVITY_CUSTOM_ENDPOINT       | http://localhost:4588/v1/                   | network_connectivity_custom_endpoint       | networkconnectivity      | https://networkconnectivity.googleapis.com/v1/               |
| GOOGLE_NETWORK_CONNECTIVITYV1_CUSTOM_ENDPOINT     | http://localhost:4588/v1/                   | network_connectivityv1_custom_endpoint     | networkconnectivityv1    | https://networkconnectivity.googleapis.com/v1/               |
| GOOGLE_NETWORK_MANAGEMENT_CUSTOM_ENDPOINT         | http://localhost:4588/v1/                   | network_management_custom_endpoint         | networkmanagement        | https://networkmanagement.googleapis.com/v1/                 |
| GOOGLE_NETWORK_MANAGEMENTV1_CUSTOM_ENDPOINT       | http://localhost:4588/v1/                   | network_managementv1_custom_endpoint       | networkmanagementv1      | https://networkmanagement.googleapis.com/v1/                 |
| GOOGLE_NETWORK_SECURITY_CUSTOM_ENDPOINT           | http://localhost:4588/v1/                   | network_security_custom_endpoint           | networksecurity          | https://networksecurity.googleapis.com/v1/                   |
| GOOGLE_NETWORK_SERVICES_CUSTOM_ENDPOINT           | http://localhost:4588/v1/                   | network_services_custom_endpoint           | networkservices          | https://networkservices.googleapis.com/v1/                   |
| GOOGLE_OBSERVABILITY_CUSTOM_ENDPOINT              | http://localhost:4588/v1/                   | observability_custom_endpoint              | observability            | https://observability.googleapis.com/v1/                     |
| GOOGLE_ORACLE_DATABASE_CUSTOM_ENDPOINT            | http://localhost:4588/v1/                   | oracle_database_custom_endpoint            | oracledatabase           | https://oracledatabase.googleapis.com/v1/                    |
| GOOGLE_ORG_POLICY_CUSTOM_ENDPOINT                 | http://localhost:4588/v2/                   | org_policy_custom_endpoint                 | orgpolicy                | https://orgpolicy.googleapis.com/v2/                         |
| GOOGLE_OS_CONFIG_CUSTOM_ENDPOINT                  | http://localhost:4588/v1/                   | os_config_custom_endpoint                  | osconfig                 | https://osconfig.googleapis.com/v1/                          |
| GOOGLE_OS_CONFIG_V2_CUSTOM_ENDPOINT               | http://localhost:4588/v2/                   | os_config_v2_custom_endpoint               | osconfigv2               | https://osconfig.googleapis.com/v2/                          |
| GOOGLE_OS_LOGIN_CUSTOM_ENDPOINT                   | http://localhost:4588/v1/                   | os_login_custom_endpoint                   | oslogin                  | https://oslogin.googleapis.com/v1/                           |
| GOOGLE_PARALLELSTORE_CUSTOM_ENDPOINT              | http://localhost:4588/v1/                   | parallelstore_custom_endpoint              | parallelstore            | https://parallelstore.googleapis.com/v1/                     |
| GOOGLE_PARAMETER_MANAGER_CUSTOM_ENDPOINT          | http://localhost:4588/v1/                   | parameter_manager_custom_endpoint          | parametermanager         | https://parametermanager.googleapis.com/v1/                  |
| GOOGLE_PARAMETER_MANAGER_REGIONAL_CUSTOM_ENDPOINT | http://localhost:4588/v1/                   | parameter_manager_regional_custom_endpoint | parametermanagerregional | https://parametermanager.{{location}}.rep.googleapis.com/v1/ |
| GOOGLE_PRIVATECA_CUSTOM_ENDPOINT                  | http://localhost:4588/v1/                   | privateca_custom_endpoint                  | privateca                | https://privateca.googleapis.com/v1/                         |
| GOOGLE_PRIVILEGED_ACCESS_MANAGER_CUSTOM_ENDPOINT  | http://localhost:4588/v1/                   | privileged_access_manager_custom_endpoint  | privilegedaccessmanager  | https://privilegedaccessmanager.googleapis.com/v1/           |
| GOOGLE_PUBLIC_CA_CUSTOM_ENDPOINT                  | http://localhost:4588/v1/                   | public_ca_custom_endpoint                  | publicca                 | https://publicca.googleapis.com/v1/                          |
| GOOGLE_PUBSUB_CUSTOM_ENDPOINT                     | http://localhost:4588/v1/                   | pubsub_custom_endpoint                     | pubsub                   | https://pubsub.googleapis.com/v1/                            |
| GOOGLE_PUBSUB_LITE_CUSTOM_ENDPOINT                | http://localhost:4588/v1/admin/             | pubsub_lite_custom_endpoint                | pubsublite               | https://{{region}}-pubsublite.googleapis.com/v1/admin/       |
| GOOGLE_RECAPTCHA_ENTERPRISE_CUSTOM_ENDPOINT       | http://localhost:4588/v1/                   | recaptcha_enterprise_custom_endpoint       | recaptchaenterprise      | https://recaptchaenterprise.googleapis.com/v1/               |
| GOOGLE_REDIS_CUSTOM_ENDPOINT                      | http://localhost:4588/v1/                   | redis_custom_endpoint                      | redis                    | https://redis.googleapis.com/v1/                             |
| GOOGLE_RESOURCE_MANAGER_CUSTOM_ENDPOINT           | http://localhost:4588/v1/                   | resource_manager_custom_endpoint           | resourcemanager          | https://cloudresourcemanager.googleapis.com/v1/              |
| GOOGLE_RESOURCE_MANAGER_V3_CUSTOM_ENDPOINT        | http://localhost:4588/v3/                   | resource_manager_v3_custom_endpoint        | resourcemanagerv3        | https://cloudresourcemanager.googleapis.com/v3/              |
| GOOGLE_SECRET_MANAGER_CUSTOM_ENDPOINT             | http://localhost:4588/v1/                   | secret_manager_custom_endpoint             | secretmanager            | https://secretmanager.googleapis.com/v1/                     |
| GOOGLE_SECRET_MANAGER_REGIONAL_CUSTOM_ENDPOINT    | http://localhost:4588/v1/                   | secret_manager_regional_custom_endpoint    | secretmanagerregional    | https://secretmanager.{{location}}.rep.googleapis.com/v1/    |
| GOOGLE_SECURE_SOURCE_MANAGER_CUSTOM_ENDPOINT      | http://localhost:4588/v1/                   | secure_source_manager_custom_endpoint      | securesourcemanager      | https://securesourcemanager.googleapis.com/v1/               |
| GOOGLE_SECURITY_CENTER_CUSTOM_ENDPOINT            | http://localhost:4588/v1/                   | security_center_custom_endpoint            | securitycenter           | https://securitycenter.googleapis.com/v1/                    |
| GOOGLE_SECURITY_CENTER_MANAGEMENT_CUSTOM_ENDPOINT | http://localhost:4588/v1/                   | security_center_management_custom_endpoint | securitycentermanagement | https://securitycentermanagement.googleapis.com/v1/          |
| GOOGLE_SECURITY_CENTER_V2_CUSTOM_ENDPOINT         | http://localhost:4588/v2/                   | security_center_v2_custom_endpoint         | securitycenterv2         | https://securitycenter.googleapis.com/v2/                    |
| GOOGLE_SECURITYPOSTURE_CUSTOM_ENDPOINT            | http://localhost:4588/v1/                   | securityposture_custom_endpoint            | securityposture          | https://securityposture.googleapis.com/v1/                   |
| GOOGLE_SERVICE_DIRECTORY_CUSTOM_ENDPOINT          | http://localhost:4588/v1/                   | service_directory_custom_endpoint          | servicedirectory         | https://servicedirectory.googleapis.com/v1/                  |
| GOOGLE_SERVICE_MANAGEMENT_CUSTOM_ENDPOINT         | http://localhost:4588/v1/                   | service_management_custom_endpoint         | servicemanagement        | https://servicemanagement.googleapis.com/v1/                 |
| GOOGLE_SERVICE_NETWORKING_CUSTOM_ENDPOINT         | http://localhost:4588/v1/                   | service_networking_custom_endpoint         | servicenetworking        | https://servicenetworking.googleapis.com/v1/                 |
| GOOGLE_SERVICE_USAGE_CUSTOM_ENDPOINT              | http://localhost:4588/v1/                   | service_usage_custom_endpoint              | serviceusage             | https://serviceusage.googleapis.com/v1/                      |
| GOOGLE_SITE_VERIFICATION_CUSTOM_ENDPOINT          | http://localhost:4588/siteVerification/v1/  | site_verification_custom_endpoint          | siteverification         | https://www.googleapis.com/siteVerification/v1/              |
| GOOGLE_SOURCE_REPO_CUSTOM_ENDPOINT                | http://localhost:4588/v1/                   | source_repo_custom_endpoint                | sourcerepo               | https://sourcerepo.googleapis.com/v1/                        |
| GOOGLE_SPANNER_CUSTOM_ENDPOINT                    | http://localhost:4588/v1/                   | spanner_custom_endpoint                    | spanner                  | https://spanner.googleapis.com/v1/                           |
| GOOGLE_SQL_CUSTOM_ENDPOINT                        | http://localhost:4588/sql/v1beta4/          | sql_custom_endpoint                        | sql                      | https://sqladmin.googleapis.com/sql/v1beta4/                 |
| GOOGLE_STORAGE_BATCH_OPERATIONS_CUSTOM_ENDPOINT   | http://localhost:4588/v1/                   | storage_batch_operations_custom_endpoint   | storagebatchoperations   | https://storagebatchoperations.googleapis.com/v1/            |
| GOOGLE_STORAGE_CONTROL_CUSTOM_ENDPOINT            | http://localhost:4588/v2/                   | storage_control_custom_endpoint            | storagecontrol           | https://storage.googleapis.com/v2/                           |
| GOOGLE_STORAGE_FTP_CUSTOM_ENDPOINT                | http://localhost:4588/v1/                   | storage_ftp_custom_endpoint                | storageftp               | https://ftp.googleapis.com/v1/                               |
| GOOGLE_STORAGE_CUSTOM_ENDPOINT                    | http://localhost:4588/storage/v1/           | storage_custom_endpoint                    | storage                  | https://storage.googleapis.com/storage/v1/                   |
| GOOGLE_STORAGE_INSIGHTS_CUSTOM_ENDPOINT           | http://localhost:4588/v1/                   | storage_insights_custom_endpoint           | storageinsights          | https://storageinsights.googleapis.com/v1/                   |
| GOOGLE_STORAGE_TRANSFER_CUSTOM_ENDPOINT           | http://localhost:4588/v1/                   | storage_transfer_custom_endpoint           | storagetransfer          | https://storagetransfer.googleapis.com/v1/                   |
| GOOGLE_TAGS_LOCATION_CUSTOM_ENDPOINT              | http://localhost:4588/v3/                   | tags_location_custom_endpoint              | tagslocation             | https://{{location}}-cloudresourcemanager.googleapis.com/v3/ |
| GOOGLE_TRANSCODER_CUSTOM_ENDPOINT                 | http://localhost:4588/v1/                   | transcoder_custom_endpoint                 | transcoder               | https://transcoder.googleapis.com/v1/                        |
| GOOGLE_VECTOR_SEARCH_CUSTOM_ENDPOINT              | http://localhost:4588/v1/                   | vector_search_custom_endpoint              | vectorsearch             | https://vectorsearch.googleapis.com/v1/                      |
| GOOGLE_VERTEX_AI_CUSTOM_ENDPOINT                  | http://localhost:4588/v1/                   | vertex_ai_custom_endpoint                  | vertexai                 | https://{{region}}-aiplatform.googleapis.com/v1/             |
| GOOGLE_VMWAREENGINE_CUSTOM_ENDPOINT               | http://localhost:4588/v1/                   | vmwareengine_custom_endpoint               | vmwareengine             | https://vmwareengine.googleapis.com/v1/                      |
| GOOGLE_VPC_ACCESS_CUSTOM_ENDPOINT                 | http://localhost:4588/v1/                   | vpc_access_custom_endpoint                 | vpcaccess                | https://vpcaccess.googleapis.com/v1/                         |
| GOOGLE_WORKBENCH_CUSTOM_ENDPOINT                  | http://localhost:4588/v2/                   | workbench_custom_endpoint                  | workbench                | https://notebooks.googleapis.com/v2/                         |
| GOOGLE_WORKFLOWS_CUSTOM_ENDPOINT                  | http://localhost:4588/v1/                   | workflows_custom_endpoint                  | workflows                | https://workflows.googleapis.com/v1/                         |
| GOOGLE_WORKLOAD_IDENTITY_CUSTOM_ENDPOINT          | http://localhost:4588/v1/                   | workload_identity_custom_endpoint          | workloadidentity         | https://workloadidentity.googleapis.com/v1/                  |
| GOOGLE_WORKSTATIONS_CUSTOM_ENDPOINT               | http://localhost:4588/v1/                   | workstations_custom_endpoint               | workstations             | https://workstations.googleapis.com/v1/                      |
