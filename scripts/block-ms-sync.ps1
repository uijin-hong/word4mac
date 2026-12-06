# Run as Administrator inside Windows 11 guest
# Blocks Edge MS account sync, Windows OneDrive sync, and Office cloud sign-in/connected experiences
# while preserving already-activated perpetual Office licenses.

$ErrorActionPreference = "SilentlyContinue"

Stop-Process -Name WINWORD,EXCEL,POWERPNT,OUTLOOK,ONENOTE,OneDrive,msedge -Force

# 1. Microsoft Edge: block sign-in and profile sync
$edge = "HKLM:\SOFTWARE\Policies\Microsoft\Edge"
New-Item -Path $edge -Force | Out-Null
New-ItemProperty -Path $edge -Name "BrowserSignin" -Value 0 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path $edge -Name "SyncDisabled" -Value 1 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path $edge -Name "ImplicitSignInEnabled" -Value 0 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path $edge -Name "NonRemovableProfileEnabled" -Value 0 -PropertyType DWord -Force | Out-Null

# 2. Windows OneDrive: disable file sync
$od = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\OneDrive"
New-Item -Path $od -Force | Out-Null
New-ItemProperty -Path $od -Name "DisableFileSyncNGSC" -Value 1 -PropertyType DWord -Force | Out-Null

# 3. Office: block cloud sign-in & connected experiences, default to local save
$officeSignIn = "HKLM:\SOFTWARE\Policies\Microsoft\Office\16.0\Common\SignIn"
New-Item -Path $officeSignIn -Force | Out-Null
New-ItemProperty -Path $officeSignIn -Name "SignInOptions" -Value 3 -PropertyType DWord -Force | Out-Null

$officePriv = "HKLM:\SOFTWARE\Policies\Microsoft\Office\16.0\Common\Privacy"
New-Item -Path $officePriv -Force | Out-Null
New-ItemProperty -Path $officePriv -Name "ControllerConnectedServicesEnabled" -Value 2 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path $officePriv -Name "UserContentDisabled" -Value 2 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path $officePriv -Name "DownloadContentDisabled" -Value 2 -PropertyType DWord -Force | Out-Null

$userGen = "HKCU:\Software\Microsoft\Office\16.0\Common\General"
New-Item -Path $userGen -Force | Out-Null
New-ItemProperty -Path $userGen -Name "PreferCloudSaveLocations" -Value 0 -PropertyType DWord -Force | Out-Null

# 4. Clear cached Office cloud identity tokens (sign out in Word UI first if currently signed in)
Remove-Item -Path "$env:LOCALAPPDATA\Microsoft\IdentityCache","$env:LOCALAPPDATA\Microsoft\OneAuth" -Recurse -Force

Write-Output "Edge, OneDrive, and Office cloud sync policies applied."
