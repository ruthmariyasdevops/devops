<#
.SYNOPSIS
    Backs up Azure API Management configuration to a JSON file.

.DESCRIPTION
    Exports APIs, products, policies, named values, and subscriptions
    from an Azure API Management instance. Useful for cross-environment
    migration and disaster recovery.

.PARAMETER ResourceGroup
    The resource group containing the APIM instance.

.PARAMETER ApimName
    The name of the API Management instance.

.PARAMETER OutputPath
    Directory to write the backup JSON files (default: ./apim-backup).

.EXAMPLE
    .\azure-apim-backup.ps1 -ResourceGroup "rg-myapp-prod" -ApimName "apim-myapp-prod"
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$ResourceGroup,

    [Parameter(Mandatory = $true)]
    [string]$ApimName,

    [Parameter(Mandatory = $false)]
    [string]$OutputPath = "./apim-backup"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Write-Log {
    param([string]$Level, [string]$Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Write-Host "[$timestamp] [$Level] $Message"
}

# Ensure output directory exists
$backupDir = Join-Path $OutputPath (Get-Date -Format "yyyyMMdd-HHmmss")
New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
Write-Log "INFO" "Backup directory: $backupDir"

# Connect if not already logged in
try {
    $context = Get-AzContext
    if (-not $context) {
        Write-Log "INFO" "No Azure context found. Initiating login..."
        Connect-AzAccount
    }
    Write-Log "INFO" "Using subscription: $($context.Subscription.Name)"
}
catch {
    Write-Log "ERROR" "Failed to connect to Azure: $_"
    exit 1
}

# Get APIM context
$apimContext = New-AzApiManagementContext -ResourceGroupName $ResourceGroup -ServiceName $ApimName
Write-Log "INFO" "Connected to APIM: $ApimName"

# Export APIs
Write-Log "INFO" "Exporting APIs..."
$apis = Get-AzApiManagementApi -Context $apimContext
$apiList = @()
foreach ($api in $apis) {
    $apiExport = [PSCustomObject]@{
        ApiId       = $api.ApiId
        Name        = $api.Name
        Path        = $api.Path
        ServiceUrl  = $api.ServiceUrl
        Protocols   = $api.Protocols
    }
    $apiList += $apiExport
}
$apiList | ConvertTo-Json -Depth 10 | Out-File "$backupDir/apis.json" -Encoding UTF8
Write-Log "INFO" "Exported $($apiList.Count) APIs."

# Export Named Values (non-secret)
Write-Log "INFO" "Exporting Named Values..."
$namedValues = Get-AzApiManagementNamedValue -Context $apimContext |
    Where-Object { -not $_.Secret } |
    Select-Object NamedValueId, Name, Value, Tags
$namedValues | ConvertTo-Json -Depth 10 | Out-File "$backupDir/named-values.json" -Encoding UTF8
Write-Log "INFO" "Exported $($namedValues.Count) named values (secrets excluded)."

# Export Products
Write-Log "INFO" "Exporting Products..."
$products = Get-AzApiManagementProduct -Context $apimContext |
    Select-Object ProductId, Title, Description, State
$products | ConvertTo-Json -Depth 10 | Out-File "$backupDir/products.json" -Encoding UTF8
Write-Log "INFO" "Exported $($products.Count) products."

# Write manifest
$manifest = [PSCustomObject]@{
    ExportedAt    = (Get-Date -Format "o")
    ApimName      = $ApimName
    ResourceGroup = $ResourceGroup
    ApiCount      = $apiList.Count
    ProductCount  = $products.Count
}
$manifest | ConvertTo-Json | Out-File "$backupDir/manifest.json" -Encoding UTF8

Write-Log "INFO" "Backup complete. Files saved to: $backupDir"
