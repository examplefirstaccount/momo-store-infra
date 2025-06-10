# Setting Up Yandex Cloud CLI and Terraform

## 1. Install and Configure Yandex Cloud CLI

Follow the official quickstart [guide](https://yandex.cloud/ru/docs/cli/quickstart).

1. Obtain an OAuth token for your Yandex account: https://oauth.yandex.ru/authorize?response_type=token&client_id=1a6990aa636648e9b2ef855fa7bec2fb

2. Install the Yandex Cloud CLI and initialize it interactively:
```sh
curl -sSL https://storage.yandexcloud.net/yandexcloud-yc/install.sh | bash
yc init
```

3. Verify the CLI is working:
```sh
yc config list
```

## 2. Create a Service Account for Terraform

Terraform requires a Service Account (SA) with editor role in Yandex Cloud to manage resources.
We'll create it via the CLI (though you can also use the web console).

1. Create service account
```sh
yc iam service-account create --name terraform-sa
```

2. Assign editor (or admin) role
```sh
yc resource-manager folder add-access-binding <folder_name_or_id_> \
  --role editor \
  --subject serviceAccount:<SA_ID>
```

## 3. Set Up Authentication for Terraform

To allow Terraform to use this service account, we need to:

1. Generate an authorized key for the SA.
```sh
yc iam key create \
  --service-account-id <SA_ID> \
  --folder-name <FOLDER_NAME> \
  --output terraform-sa-key.json
```

- <SA_ID>: The service account ID from step 2.
- <FOLDER_NAME>: The folder where the SA was created.
- The key is saved to `terraform-sa-key.json` — keep this file secure!

2. Configure a dedicated CLI profile to manage the SA.
```sh
yc config profile create terraform-profile
yc config set service-account-key terraform-sa-key.json
yc config set cloud-id <CLOUD_ID>
yc config set folder-id <FOLDER_ID>
```

## 4. Set Environment Variables for Terraform

Terraform needs these variables to authenticate with Yandex Cloud:
```sh
export TF_VAR_token=$(yc iam create-token)
export TF_VAR_cloud_id=$(yc config get cloud-id)
export TF_VAR_folder_id=$(yc config get folder-id)
```
- Add these to your shell startup file (e.g., `~/.bashrc` or `~/.zshrc`) if needed.

## 5. Install Terraform

Follow the official quickstart [guide](https://developer.hashicorp.com/terraform/tutorials/aws-get-started/install-cli) or just use this script:

```sh
sudo apt-get update && sudo apt-get install -y gnupg software-properties-common

wget -O- https://apt.releases.hashicorp.com/gpg | \
gpg --dearmor | \
sudo tee /usr/share/keyrings/hashicorp-archive-keyring.gpg > /dev/null

gpg --no-default-keyring \
--keyring /usr/share/keyrings/hashicorp-archive-keyring.gpg \
--fingerprint

echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(grep -oP '(?<=UBUNTU_CODENAME=).*' /etc/os-release || lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list

sudo apt update

sudo apt-get install terraform

terraform -help
```

## 6. Configure provider

1. Move old provider, if you had one before
```sh
mv ~/.terraformrc ~/.terraformrc.old
```

2. Create new provider file in home directory 
```sh
nano ~/.terraformrc
```

Add the following block of code there:
```
provider_installation {
  network_mirror {
    url = "https://terraform-mirror.yandexcloud.net/"
    include = ["registry.terraform.io/*/*"]
  }
  direct {
    exclude = ["registry.terraform.io/*/*"]
  }
}
```

3. Initialize the provider
```sh
terraform init
```

## Optional: Configure backend in S3

1. Create static access key for SA
```sh
yc iam access-key create --service-account-name terraform-sa
```

Result:
```yaml
access_key:
  id: aje6t3vsbj8l********
  service_account_id: ajepg0mjt06s********
  created_at: "2018-11-22T14:37:51Z"
  key_id: 0n8X6WY6S24N********
secret: JyTRFdqw8t1kh2-OJNz4JX5ZTz9Dj1rI********
```

2. Save `key_id` and `secret` to corresponding env variables
```sh
export AWS_ACCESS_KEY_ID="<key_id>"
export AWS_SECRET_ACCESS_KEY="<secret>"
terraform init
```

Or store them in `backend.tfvars` 
```ini
access_key = "<key_id>"
secret_key = "<secret>"
```

Then apply new config
```sh
terraform init -backend-config=backend.tfvars
```
