<#
.SYNOPSIS
    PowerShell: Compare Windows Versions Correctly with [version]
.DESCRIPTION
    PowerShell command examples from the Darien's Tips walkthrough.
    Run selected commands interactively. This is a reference for a lab session.
    Use B before C. Sections D and E are independent. Run F before G.
    D1 intentionally produces three conversion errors. Run each line separately.
    F reads local Windows registry and CIM data. G illustrates one sample minimum.
.NOTES
    Title: PowerShell: Compare Windows Versions Correctly with [version]
    Author: Darien Hawkins
    Channel: Darien's Tips
    Purpose: Compare and sort Windows versions and inspect a local Windows build.
    Source title-script: PSWINVERCOMP_Title-Script_20261214.txt
    Preparation date: 2026-12-14
    Tested environment (author): Windows PowerShell 5.1 and PowerShell 7.7.1 on Windows
    Usage: Open this file in an editor and run selected examples in a fresh session.
    Prerequisites: Standard local shell with read access to the Windows registry and CIM.
    Warnings: D1 fails by design. Verify all four F inputs before G. Do not use these
    examples unattended or treat the G results as a security compliance determination.
#>

#region B - 00:53 - Comparing Windows Versions as Strings
# In-memory example. The two assignments are also needed in C.
$Old = '10.0.26200.9974'
$New = '10.0.26200.10248'

# False. Both values are strings.
$New -gt $Old

# Inspect both input types.
"$Old = $($Old.GetType().FullName)" ; "$New = $($New.GetType().FullName)"
#endregion

#region C - 01:34 - Comparing Windows Versions Using [version]
# Run B first. True. The casts apply to this expression.
[version]$New -gt [version]$Old

# System.String followed by System.Version.
"$New = $($New.GetType().FullName)" ; "$New = $(([version]$New).GetType().FullName)"

# Major 10, minor 0, build 26200, revision 10248.
[version]$New
#endregion

#region D - 02:33 - Why Numeric Data Types Do Not Work
# D1. EXPECTED ERRORS. Select and run just one of the next three lines at a time.
# A full dotted Windows version cannot be converted to one scalar number.
[decimal]'10.0.26200.10248'
[double]'10.0.26200.10248'
[float]'10.0.26200.10248'

# D2. All three return False. The digits after the point form a fraction.
[decimal]'26200.10248' -gt [decimal]'26200.9974'
[double]'26200.10248' -gt [double]'26200.9974'
[float]'26200.10248' -gt [float]'26200.9974'

# D3. True. The revision is a separate integer.
[version]'10.0.26200.10248' -gt [version]'10.0.26200.9974'
#endregion

#region E - 03:09 - Sorting Windows Versions
# Create the sample array once. Each subsequent pipeline is independent.
$Versions = @(
    '10.0.26200.10253'
    '10.0.26200.8117'
    '10.0.26200.7628'
    '10.0.26200.6584'
    '10.0.26200.9974'
    '10.0.26200.10075'
    '10.0.26200.10248'
)

# String keys. The first revision is 10075.
$Versions | Sort-Object

# Version keys, ascending. The first revision is 6584.
$Versions | Sort-Object -Property { [version]$_ }

# Version keys, descending. The first revision is 10253.
$Versions | Sort-Object -Property { [version]$_ } -Descending
#endregion

#region F - 03:49 - Retrieving the Full Windows Version
# Local Windows computer. Read access to this key is required.
$RegPath = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
$OS = Get-ItemProperty -Path $RegPath

# DisplayVersion is a release label. Verify the other four fields before continuing.
$OS | Select-Object DisplayVersion,
    CurrentMajorVersionNumber,
    CurrentMinorVersionNumber,
    CurrentBuild,
    UBR

# Stop if a required field is missing or malformed. Treat incomplete data as unknown.
$WindowsVersion = [version]::new(
    $OS.CurrentMajorVersionNumber,
    $OS.CurrentMinorVersionNumber,
    $OS.CurrentBuild,
    $OS.UBR
)

# Format for display. Keep the version object in the session for G.
$WindowsVersion.ToString()

# Independent CIM comparison. The author's lab returned a version without the UBR.
(Get-CimInstance Win32_OperatingSystem).Version
#endregion

#region G - 04:25 - Performing a Minimum-Version Check
# Complete F first. Sample only, Windows 11 25H2 standard update of December 8, 2026.
# The simple numeric check can also return True for a different build family.
$MinimumVersion = [version]'10.0.26200.10248'
$WindowsVersion -ge $MinimumVersion

# Keep both variables. This guard compares the base build only.
# Verify the product, release and servicing method separately, including Hotpatch.
if ($WindowsVersion.Build -ne $MinimumVersion.Build) {
    'Different OS build family.'
} elseif ($WindowsVersion -ge $MinimumVersion) {
    'Minimum version requirement satisfied.'
} else {
    'Below the specified minimum version.'
}
#endregion
