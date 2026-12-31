# Garage Single Node

We build a complete, locally runnable S3-compatible object storage environment unsing:

* **Garage v2.6.0**: S3-Compatible object storage.
* **Garage WebUi v1.1.0**: Web interface for managing buckets, objects, access keys and permissions.

## Generate secrets before starting

```shell
# Generate rpc_secret
openssl rand -hex 32

# Generate admin_token (base64 recommended)
openssl rand -base64 32
```

or run the `garage-single/scripts` to create the `garage-single/.env` with all the needed secrets.
Environment variables are defined in the `garage-single/compose.yml` and removed in the `garage-single/garage.toml`

## Starting and Initializing the Cluster

```shell
# Start the containers
docker compose up -d

# Verify Garage is healthy. Wait until both containers show `healthy` or `running`.
docker ps

# See the node (it will show "NO ROLE ASSIGNED")
docker exec garage /garage status
```

You will see similar to:

```text
==== HEALTHY NODES ====
ID                Hostname  Address             Tags  Zone  Capacity          DataAvail
1911db8ef49ad7a9  garage    192.168.x.x:3901              NO ROLE ASSIGNED
```

```shell
# Assign a layout (required even for single node)
# Garage requires an explicit cluster layout assignment before buckets can be created
# Get the Node ID.
NODE_ID=$(docker compose exec -T garage /garage status | awk '/NO ROLE ASSIGNED/{print $1; exit}')
docker exec garage /garage layout assign -z dc1 -c 1G <NODE_ID>
docker exec garage /garage layout apply --version 1

# Verify
docker exec garage /garage status

# Create a bucket. Change the name `my-bucket` with your own
docker exec garage /garage bucket create my-bucket

# Create an access key. Change the nane `my-key`
docker exec garage /garage key create my-key

# Grant read/write permissions. Do not forget to adjust here if changed.
docker exec garage /garage bucket allow --read --write --owner my-bucket --key my-key
```

The `key create` command outputs a **Key ID** and **Secret key**. Save these for the REST API section.

## Accessing the WebUI

| URL                   | Purpose                                |
|-----------------------|----------------------------------------|
| http://localhost:3909 | WebUI (buckets, keys, objects, layout) |
| http://localhost:3900 | S3 API endpoint                        |
| http://localhost:3902 | Static website hosting                 |
| http://localhost:3903 | Admin API (used by the WebUI)          |

### Authentication

By default, the WebUI (khairul169/garage-webui:1.1.0) reads the `admin_token` from `garage-single/garage.toml` and uses
it for
authentication. If no `AUTH_USER_PASS` is configured, you may be prompted for the admin token directly, or the UI may
auto-authenticate using the token from the mounted config file.

If you enabled `AUTH_USER_PASS`, log in with the username and password you hashed. To generate a bcrypt hash:

```shell
htpasswd -nbBC 10 "admin" "your-password"
```

This outputs something like `admin:$2y$10$....` In `docker-compose.yml`, escape the `$` signs:

```yaml
AUTH_USER_PASS: "admin:$$2y$$10$$YOUR_HASH_HERE"
```

## Quick reference

```shell
# Status / layout
docker compose exec garage /garage status
docker compose exec garage /garage layout show

# Keys & buckets
docker compose exec garage /garage key list
docker compose exec garage /garage bucket list

# Stop
docker compose down

# Full wipe
docker compose down && rm -rf meta/* data/*
```