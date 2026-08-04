---
title: Privately Connected Foundry
description: Deploy and access a private Azure AI Foundry proof of concept
---

## Overview

Private Azure AI Foundry chat app hosted in Azure Container Apps. A Windows VM in
the virtual network provides browser and RDP access through Azure Bastion.

## Prerequisites

* Azure CLI and an Azure subscription
* Permission to create resources and role assignments
* A VM password stored outside this repository

## Deploy

Run from the repository root:

```bash
az login
az extension add --name containerapp --upgrade

RG=rg-private-foundry
LOCATION=swedencentral
DEPLOYMENT=foundry-poc

az group create --name "$RG" --location "$LOCATION"
az deployment group create \
	--name "$DEPLOYMENT" \
	--resource-group "$RG" \
	--template-file infra/main.bicep \
	--parameters infra/main.bicepparam
```

Build the backend in Azure Container Registry, then update the app:

```bash
ACR=$(az deployment group show \
	--name "$DEPLOYMENT" \
	--resource-group "$RG" \
	--query properties.outputs.containerRegistryLoginServer.value \
	--output tsv)

az acr build \
	--registry "${ACR%%.*}" \
	--image costestimation-backend:latest \
	src/backend

az containerapp update \
	--name ca-costestimation-backend \
	--resource-group "$RG" \
	--image "$ACR/costestimation-backend:latest"
```

## Open The App

Get the private app URL:

```bash
FQDN=$(az deployment group show \
	--name "$DEPLOYMENT" \
	--resource-group "$RG" \
	--query properties.outputs.containerAppFqdn.value \
	--output tsv)
echo "https://$FQDN"
```

Open this URL in a browser on the management VM. It is not reachable from the
public internet.

## Connect To The VM

### Azure Portal

1. Open **Virtual machines** > **cost-estimation-mgnt-vm**.
2. Select **Connect** > **Bastion**.
3. Enter the username `local-admin` and the VM password, then select **Connect**.

If the password is unknown, use **Help** > **Reset password** on the VM first.

### Native RDP Client

Start a Bastion tunnel and keep the command running:

```bash
VM_ID=$(az vm show \
	--name cost-estimation-mgnt-vm \
	--resource-group "$RG" \
	--query id \
	--output tsv)

az network bastion tunnel \
	--name cost-estimation-bastion \
	--resource-group "$RG" \
	--target-resource-id "$VM_ID" \
	--resource-port 3389 \
	--port 13389
```

Connect an RDP client to `127.0.0.1:13389` with username `local-admin`.

### References

* [Connect Azure VM using the native RDP client through Bastion](https://benoit-gaumard.io/post/31-azure-bastion-tunnel-rdp/)
* [Connect to a VM using Bastion - Windows native client](https://learn.microsoft.com/en-us/azure/bastion/connect-vm-native-client-windows)

## Remove

```bash
az group delete --name "$RG" --yes
```
