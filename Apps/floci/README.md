---
site: https://floci.io/floci/
source: https://github.com/floci-io/floci
keywords: [aws, aws emulator, cloud, s3, testing, developer, LocalStack]
screenshots: [S3 buckets in the web console, Key explorer]
services:
  - { name: Web Console, path: /_floci/ui, icon: monitor }
  - { name: AWS API endpoint, path: /, icon: server }
variables:
  - name: FLOCI_DEFAULT_REGION
    group: Server
    default: "us-east-1"
    description: >-
      AWS region used when a request names none. Any real AWS
      region works.
  - name: FLOCI_DEFAULT_ACCOUNT_ID
    group: Server
    default: "000000000000"
    description: >-
      Account ID used in ARNs when your access key is not a
      12-digit number.
  - name: FLOCI_HOSTNAME
    group: Server
    default: ""
    description: >-
      Replaces only the host part of FLOCI_BASE_URL in the links
      Floci hands back.
  - name: FLOCI_AUTH_VALIDATE_SIGNATURES
    group: Security
    default: "false"
    description: >-
      Set to true to check the SigV4 signature of every request.
      Off means any access key and secret work.
  - name: FLOCI_AUTH_PRESIGN_SECRET
    group: Security
    default: "local-emulator-secret"
    description: >-
      Secret used to sign and check pre-signed URLs. Set your
      own if other people can reach Floci.
  - name: FLOCI_SECURITY_EXTRA_CORS_ALLOWED_ORIGINS
    group: Security
    default: ""
    description: >-
      Comma-separated browser origins allowed to call Floci
      directly, like http://192.168.1.20:3000.
  - name: FLOCI_STORAGE_SERVICES_S3_MODE
    group: Storage
    default: ""
    description: >-
      Storage mode for S3 only (memory, persistent, hybrid or
      wal). Blank follows FLOCI_STORAGE_MODE. Same pattern works
      for DYNAMODB, SQS, SNS, SSM, LAMBDA, SECRETSMANAGER and more.
  - name: FLOCI_STORAGE_WAL_COMPACTION_INTERVAL_MS
    group: Storage
    default: "30000"
    description: >-
      How often, in milliseconds, the write-ahead log is
      compacted.
  - name: FLOCI_STORAGE_PRUNE_VOLUMES_ON_DELETE
    group: Storage
    default: "false"
    description: >-
      Set to true to remove the Docker volume of an RDS,
      OpenSearch or MSK resource as soon as you delete it.
  - name: FLOCI_SERVICES_UI_ENABLED
    group: Web console
    default: "true"
    description: >-
      Set to false to turn the web console off.
  - name: FLOCI_SERVICES_UI_IMAGE
    group: Web console
    default: "floci/floci-ui:0.9.0"
    description: >-
      Console image to run. Any console that follows the Floci
      console contract works.
  - name: FLOCI_SERVICES_UI_KEEP_RUNNING_ON_SHUTDOWN
    group: Web console
    default: "false"
    description: >-
      Set to true to leave the console container running when
      Floci stops.
  - name: FLOCI_SERVICES_LAMBDA_ENABLED
    group: Services
    default: "true"
    description: >-
      Set to false to turn Lambda off. Every service has one,
      like FLOCI_SERVICES_S3_ENABLED or FLOCI_SERVICES_RDS_ENABLED.
  - name: FLOCI_SERVICES_LAMBDA_HOT_RELOAD_ENABLED
    group: Services
    default: "false"
    description: >-
      Set to true to reload Lambda code from a watched folder
      without deploying again.
  - name: FLOCI_SERVICES_SQS_ENDPOINT_STRATEGY
    group: Services
    default: "floci"
    description: >-
      Shape of SQS queue URLs. floci gives FLOCI_BASE_URL/account/name,
      aws gives the real AWS form.
  - name: FLOCI_DOCKER_SERVICE_MAX_CONTAINERS_LAMBDA
    group: Containers
    default: ""
    description: >-
      Most Lambda containers that may run at once. Blank means
      no limit. Same pattern works for RDS, ECS and others.
  - name: FLOCI_DOCKER_IMAGE_PULL_TIMEOUT_SECONDS
    group: Containers
    default: "300"
    description: >-
      How long one image pull may take before it is tried again.
---

# Floci

Floci runs AWS services on your own server, with no AWS account, no auth token and no paid tiers. Point the AWS CLI, an SDK, Terraform, CDK or your tests at it and use S3, DynamoDB, SQS, SNS, Lambda, IAM, Secrets Manager and over a hundred more services. It is a drop-in replacement for LocalStack.

## Features

- S3, DynamoDB, SQS, SNS, Lambda, Step Functions, Cognito and many more
- Lambda, RDS, ElastiCache, ECS and more run as real Docker containers
- Works with the AWS CLI, every AWS SDK, Terraform, CDK and OpenTofu
- Any access key and secret work, nothing to sign up for
- State is saved to disk and survives restarts
- Web console to browse your buckets, tables and queues

## How to use

1. Open Floci from your dashboard. The web console starts on the first visit, which takes a minute.
2. On your computer, set these and run AWS commands as usual:

```bash
export AWS_ENDPOINT_URL=http://[ZIMAOS-IP-ADDRESS]:7260
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1
aws s3 mb s3://my-bucket
```

## Before you install

Floci has no sign-in: anyone on your network can use the API on port 7260 and the web console on port 7280, so don't open these ports to the internet. The console opens at `http://[ZIMAOS-IP-ADDRESS]:7260/_floci/ui`; the first visit downloads the `floci/floci-ui` image and starts it as a second container named `floci-ui` on port 7280. Floci uses the ZimaOS Docker socket to run Lambda functions, RDS, ElastiCache, ECS and similar services as real containers, so those show up in your container list while they run. Your buckets, tables and queues are saved in `/DATA/AppData/floci/data` (`FLOCI_STORAGE_MODE=hybrid`). If you share pre-signed S3 links or SQS queue URLs with other devices, change `localhost` in `FLOCI_BASE_URL` to your ZimaOS IP. More settings are in the Variables tab and are added in the app settings.
