$ErrorActionPreference = 'Stop'

function Assert-Request {
    param([string]$Url)
    $response = Invoke-RestMethod -Uri $Url -TimeoutSec 15
    Write-Host "OK $Url"
    return $response
}

$clientDirect = Assert-Request 'http://localhost:8088/api/client'
$carsDirect = Assert-Request 'http://localhost:8089/api/car'
$clientGateway = Assert-Request 'http://localhost:8888/clients'
$carsGateway = Assert-Request 'http://localhost:8888/voitures'

if (@($clientDirect).Count -ne 3 -or @($clientGateway).Count -ne 3) {
    throw 'Trois clients attendus via les accès direct et Gateway.'
}
if (@($carsDirect).Count -ne 3 -or @($carsGateway).Count -ne 3) {
    throw 'Trois voitures attendues via les accès direct et Gateway.'
}
if (-not $carsGateway[0].client -or $carsGateway[0].client.id -ne 1) {
    throw 'La première voiture ne contient pas le client associé.'
}

$services = Assert-Request 'http://localhost:8500/v1/agent/services'
$registeredNames = @($services.PSObject.Properties.Value | ForEach-Object { $_.Service })
foreach ($name in @('gateway', 'service-client', 'service-voiture')) {
    if ($name -notin $registeredNames) {
        throw "Service absent de Consul : $name"
    }
}

Write-Host 'TP25 : tous les contrôles sont passés.'
