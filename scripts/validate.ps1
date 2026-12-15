[CmdletBinding()]
param(
    [string]$ResourceGroup = 'rg-hubspoke-lab'
)

$ErrorActionPreference = 'Stop'

Write-Host 'VNets and peerings'
foreach ($vnetName in @('vnet-hub-lab', 'vnet-spoke-prod', 'vnet-spoke-nonprod')) {
    $vnet = Get-AzVirtualNetwork -ResourceGroupName $ResourceGroup -Name $vnetName
    Write-Host "`n$vnetName $($vnet.AddressSpace.AddressPrefixes -join ', ')"
    $vnet.VirtualNetworkPeerings | Select-Object Name, PeeringState, AllowForwardedTraffic | Format-Table -AutoSize
}

Write-Host 'Network security groups'
Get-AzNetworkSecurityGroup -ResourceGroupName $ResourceGroup |
    Select-Object Name, Location |
    Format-Table -AutoSize

Write-Host 'Private endpoint'
Get-AzPrivateEndpoint -ResourceGroupName $ResourceGroup -Name 'pe-storage-blob' |
    Select-Object Name, ProvisioningState |
    Format-Table -AutoSize

Write-Host 'Private DNS zones'
Get-AzPrivateDnsZone -ResourceGroupName $ResourceGroup |
    Select-Object Name, NumberOfVirtualNetworkLinks |
    Format-Table -AutoSize

Write-Host 'Storage public access (expected: Disabled)'
Get-AzStorageAccount -ResourceGroupName $ResourceGroup |
    Select-Object StorageAccountName, PublicNetworkAccess, AllowBlobPublicAccess |
    Format-Table -AutoSize
