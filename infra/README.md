# Infrastructure

Azure resources for this project are **provisioned manually**, not via CI/CD.
This keeps GitHub Actions free of any standing Azure AD identity (no app
registration / service principal needed) — the pipeline only uploads already
built app content using each environment's Static Web App deployment token.

## Layout

- `main.bicep` — resource-group scoped template that deploys a Static Web App.
  Parameterized by `environmentName` (`uat` or `prod`) so uat/prod stay fully
  isolated (separate resource groups, separate Static Web Apps).
- `modules/static-web-app.bicep` — reusable Static Web App module.
- `scripts/Deploy-Infra.ps1` — Windows PowerShell script that provisions (or
  updates) one environment's infrastructure and prints its deployment token.

## Provisioning or updating an environment

Run this locally, under your own `az login` (no service principal required):

```powershell
az login
./infra/scripts/Deploy-Infra.ps1 -EnvironmentName uat
./infra/scripts/Deploy-Infra.ps1 -EnvironmentName prod
```

Each run creates the resource group (if missing), deploys/updates the Static
Web App via Bicep, and prints that environment's deployment token. Add the
printed value as the `AZURE_STATIC_WEB_APPS_API_TOKEN` secret on the matching
GitHub Environment (**Settings > Environments > uat/prod > Secrets**).

Re-run the script any time the Bicep templates change — it's safe to run
repeatedly (idempotent).
