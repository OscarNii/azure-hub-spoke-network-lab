[CmdletBinding()]
param(
    [string]$ResourceGroup = 'rg-hubspoke-lab',
    [string]$Location = 'westeurope',
    [switch]$DeployFirewall,
    [switch]$DeployBastion,
    [switch]$DeployTestVms,
    [string]$SshPublicKey = ''
)

$ErrorActionPreference = 'Stop'

if ($DeployTestVms -and [string]::IsNullOrWhiteSpace($SshPublicKey)) {
    throw 'Provide -SshPublicKey when using -DeployTestVms.'
}

if (-not (Get-Module -ListAvailable -Name Az.Resources)) {
    throw 'Az PowerShell is required. Install it with: Install-Module Az -Scope CurrentUser'
}

$context = Get-AzContext
if (-not $context) {
    throw 'Sign in first with Connect-AzAccount and select the intended subscription.'
}

Write-Host "Subscription: $($context.Subscription.Name) ($($context.Subscription.Id))"
Write-Host "Resource group: $ResourceGroup"
Write-Host "Location: $Location"
Write-Host "Optional: Firewall=$DeployFirewall Bastion=$DeployBastion TestVMs=$DeployTestVms"

if (-not (Get-AzResourceGroup -Name $ResourceGroup -ErrorAction SilentlyContinue)) {
    New-AzResourceGroup -Name $ResourceGroup -Location $Location | Out-Null
}

$template = Join-Path $PSScriptRoot '../infra/main.bicep'
$parameters = @{
    location = $Location
    deployFirewall = [bool]$DeployFirewall
    deployBastion = [bool]$DeployBastion
    deployTestVms = [bool]$DeployTestVms
    sshPublicKey = $SshPublicKey
}

Write-Host 'Running WhatIf preview...'
Get-AzResourceGroupDeploymentWhatIfResult `
    -ResourceGroupName $ResourceGroup `
    -TemplateFile $template `
    -TemplateParameterObject $parameters

$confirmation = Read-Host 'Type yes to deploy exactly this lab'
if ($confirmation -ne 'yes') {
    Write-Host 'Deployment cancelled. Nothing was deployed.'
    return
}

New-AzResourceGroupDeployment `
    -ResourceGroupName $ResourceGroup `
    -TemplateFile $template `
    -TemplateParameterObject $parameters `
    -Verbose
