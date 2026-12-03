<#
  Legendre Charge - Création des listes SharePoint
  Prérequis : module PnP.PowerShell + application Entra ID autorisée (ClientId)
  Usage    : .\create-lists.ps1 -SiteUrl "https://<tenant>.sharepoint.com/sites/<site>" -ClientId "<id>"
#>
param(
  [Parameter(Mandatory)] [string] $SiteUrl,
  [Parameter(Mandatory)] [string] $ClientId
)

Connect-PnPOnline -Url $SiteUrl -Interactive -ClientId $ClientId

# --- BORNES_RECHARGE ---
New-PnPList -Title "BORNES_RECHARGE" -Template GenericList
Add-PnPField -List "BORNES_RECHARGE" -DisplayName "NumeroBorne" -InternalName "NumeroBorne" -Type Number -AddToDefaultView
Add-PnPField -List "BORNES_RECHARGE" -DisplayName "Actif" -InternalName "Actif" -Type Boolean -AddToDefaultView
1..3 | ForEach-Object {
  Add-PnPListItem -List "BORNES_RECHARGE" -Values @{ Title = "Borne $_"; NumeroBorne = $_; Actif = $true }
}

# --- BORNES_RESERVATIONS ---
$L = "BORNES_RESERVATIONS"
New-PnPList -Title $L -Template GenericList
Add-PnPField -List $L -DisplayName "Utilisateur" -InternalName "Utilisateur" -Type User -AddToDefaultView
Add-PnPField -List $L -DisplayName "Mail" -InternalName "Mail" -Type Text -AddToDefaultView
$idB = (Get-PnPList -Identity "BORNES_RECHARGE").Id
Add-PnPFieldFromXml -List $L -FieldXml "<Field Type='Lookup' DisplayName='Borne' Name='Borne' List='{$idB}' ShowField='Title' />"
Add-PnPField -List $L -DisplayName "BorneNum" -InternalName "BorneNum" -Type Number -AddToDefaultView
Add-PnPFieldFromXml -List $L -FieldXml "<Field Type='DateTime' DisplayName='Debut' Name='Debut' Format='DateTime' />"
Add-PnPFieldFromXml -List $L -FieldXml "<Field Type='DateTime' DisplayName='Fin' Name='Fin' Format='DateTime' />"
Add-PnPField -List $L -DisplayName "Statut" -InternalName "Statut" -Type Choice -Choices "Planifiée","En cours","Terminée","Annulée" -AddToDefaultView
Add-PnPField -List $L -DisplayName "LiberationAnticipee" -InternalName "LiberationAnticipee" -Type Boolean
Add-PnPField -List $L -DisplayName "NotifEnvoyee" -InternalName "NotifEnvoyee" -Type Boolean

# --- Index (performances / délégation) ---
"Mail","BorneNum","Debut","Fin" | ForEach-Object {
  Set-PnPField -List $L -Identity $_ -Values @{ Indexed = $true }
}

Write-Host "Listes créées avec succès." -ForegroundColor Green
