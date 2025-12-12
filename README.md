# Cloud Foundry - OpenBao

This is an experiment using:

- A vendored `bao` binary for Linux x86_64 (See <https://openbao.org/downloads/>)
- The binary buildpack for CloudFoundry
- A bound RDS PostgreSQL instance named "baodb"
- A KMS instance provisioned in some AWS account somewhere and a IAM user with access to encrypt, decrypt, and describe the key

You end up with something like this:

```
                 ┌────────────────────────┐               ┌───────────────┐
                 │ Cloud.gov PaaS         │               │ AWS RDS       │
                 │                        │               │ Brokered      │
                 │     ┌─────────────┐    │               │ PGSQL Instance│
┌────────┐       │     │             ├────┼───5432────────►               │
│        │       │     │   OpenBao   │    │               └───────────────┘
│ Client ┼──443──┼─────►             │    │
│        │       │     │             │    │               ┌───────────────┐
└────────┘       │     └─────────────┴────┼───443─────────► AWS KMS       │
                 │                        │               │ Brokered      │
                 │                        │               │ SYMM Instance │
                 └────────────────────────┘               │               │
                                                          └───────────────┘
```

To use:

- Download a `bao` x86_64 binary by running `./get-bao.sh`
- Provision a KMS instance and IAM user with encrypt, decrypt, and describe permission on the instance.
  - Make sure you can run the following using the AWS_ACCESS_KEY_ID and AWS_SECRET_ACCESS_KEY values for your user:

    ```sh
    aws kms describe-key --key-id KMS-KEY-ID
    ```

- Create a new ENV.vars.yml file with the config needed to access the KMS instance. (Keep this file safe!)
- Provision a brokered RDS instance by the name "baodb"
- Push to Cloud.gov or your foundry of choice!

```sh
cf push YOUR-BAO-NAME --vars-file=ENV.vars.yml
```

- Check if it is up!

```sh
curl https://FQDN/v1/sys/seal-status

{"type":"shamir","initialized":false,"sealed":true,"t":0,"n":0,"progress":0,"nonce":"","version":"2.4.4","build_date":"2025-11-24T19:54:48Z","migration":false,"recovery_seal":false,"storage_type":"postgresql"}
```

- You need to unseal and initialize the Bao instance. This is done by SSHing into the instance and using the local `bao` binary to talk to the API over local networking:

```sh

cf ssh YOUR-BAO-NAME
cd app

# Verify the service is running
./bao status

# Populate the database and KMS stored unseal key and return recovery keys.
# A root key is also generated that should only be used for initial setup
# then revoked.
./bao operator init

 # "sealed"" should show as "false" indicating the KMS autoseal is working
./bao status
```

At this point the `bao` service is ready to use. You can use `bao` from SSH to manage the instance. On restart/restage `bao` should auto-unseal.

If you want to start over, drop the existing DB table:

```sh
cf connect-to-service YOUR-BAO-NAME baodb

drop table openbao_kv_store;
```
