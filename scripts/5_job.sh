#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

job_name="$(
  az ml job create --file jobs/evaluar.yml \
    --set inputs.candidate.path=azureml:sentimiento-local:2 \
    --set inputs.baseline.path=azureml:sentimiento-local:1 \
    --resource-group rg-mlops-miguel \
    --workspace-name mlw-mlops-miguel \
    --query name \
    --output tsv
)"

az ml job show --name "$job_name" \
  --resource-group rg-mlops-miguel \
  --workspace-name mlw-mlops-miguel \
  --query "{name:name,status:status,display_name:display_name}" \
  --output json

echo "https://ml.azure.com/runs/${job_name}?wsid=/subscriptions/be8d19ff-a54a-4aba-b213-bfa4042e406f/resourcegroups/rg-mlops-miguel/workspaces/mlw-mlops-miguel"
