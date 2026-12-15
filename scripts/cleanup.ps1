[CmdletBinding()]
param(
    [string]$ResourceGroup = 'rg-hubspoke-lab'
)

$ErrorActionPreference = 'Stop'
Write-Warning "This will permanently delete resource group '$ResourceGroup' and every resource inside it."
$confirmation = Read-Host "Type the resource group name to continue"
if ($confirmation -ne $ResourceGroup) {
    Write-Host 'Cleanup cancelled.'
    return
}

Remove-AzResourceGroup -Name $ResourceGroup -Force -Verbose
