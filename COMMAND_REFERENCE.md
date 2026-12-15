<!--
Title: PowerShell: Compare Windows Versions Correctly with [version]
Author: Darien Hawkins
Channel: Darien's Tips
Purpose: Quick reference to the PowerShell examples in sections B through G.
Source title-script: PSWINVERCOMP_Title-Script_20261214.txt
Preparation date: 2026-12-14
Tested environment (author): Windows PowerShell 5.1 and PowerShell 7.7.1 on Windows
Usage: Run each selected block on the local machine. Retain session variables between dependent blocks.
Prerequisites: Local Windows session with registry and CIM read access for F and G.
Warnings: D includes intentional conversion errors. G checks a sample minimum only.
-->

# Command reference

**PowerShell: Compare Windows Versions Correctly with [version]**

[Walkthrough and sources](README.md) · [Open the PowerShell examples](PSWINVERCOMP.ps1)

Use **Windows PowerShell 5.1** or **PowerShell 7.7.1 on Windows** to follow the tested examples. Run commands interactively, one example at a time. No administrator-only change is involved. Section D intentionally triggers three errors.

| Chapter | Procedure | Target and access | Dependency |
| --- | --- | --- | --- |
| 00:53 · B | Text comparison | Local PowerShell session on Windows, standard user | Start here |
| 01:34 · C | Version comparison | Same PowerShell session, standard user | B defines `$Old` and `$New` |
| 02:33 · D | Numeric conversion pitfalls | Local session, standard user | Independent examples |
| 03:09 · E | Sort sample inventory | Local session, standard user | Create the sample array once |
| 03:49 · F | Read the full version | Local Windows computer, registry and CIM read access | Check the four fields before construction |
| 04:25 · G | Check a minimum | Same local Windows computer, standard user | F supplies `$WindowsVersion` |

## B · Compare the strings

Run both assignments before `-gt`. The final line displays the type of each variable.

```powershell
$Old = '10.0.26200.9974'
$New = '10.0.26200.10248'

$New -gt $Old

"$Old = $($Old.GetType().FullName)" ; "$New = $($New.GetType().FullName)"
```

Verify **False**, then `System.String` for each value. The prefix matches through the third period. The next characters are `1` and `9`.

## C · Cast both operands

Keep the variables from B. The two calls to `GetType()` on the middle line show the original and converted types.

```powershell
[version]$New -gt [version]$Old

"$New = $($New.GetType().FullName)" ; "$New = $(([version]$New).GetType().FullName)"

[version]$New
```

Verify **True**, then `System.String` and `System.Version`. The object shown at the end has major `10`, minor `0`, build `26200` and revision `10248`. The variables retain their string values.

## D · Compare three approaches independently

**D1. Each line below should fail.** Run one at a time. The full version contains three separators.

```powershell
[decimal]'10.0.26200.10248'
[double]'10.0.26200.10248'
[float]'10.0.26200.10248'
```

**D2. Each comparison below returns False.** The two casts in each comparison succeed, but the portions after the point are treated as fractions.

```powershell
[decimal]'26200.10248' -gt [decimal]'26200.9974'
[double]'26200.10248' -gt [double]'26200.9974'
[float]'26200.10248' -gt [float]'26200.9974'
```

**D3. Expect True.** With the four-component versions the final comparison is between the integers 10248 and 9974.

```powershell
[version]'10.0.26200.10248' -gt [version]'10.0.26200.9974'
```

## E · Sort the seven strings

**Setup.** Create the sample data without reordering it.

```powershell
$Versions = @(
    '10.0.26200.10253'
    '10.0.26200.8117'
    '10.0.26200.7628'
    '10.0.26200.6584'
    '10.0.26200.9974'
    '10.0.26200.10075'
    '10.0.26200.10248'
)
```

**Alternatives.** Run each pipeline against that same array. Each emits the original strings. Use `-Property` to provide a calculated comparison key. `$_` represents the current item. Add `-Descending` for newest first.

```powershell
$Versions | Sort-Object

$Versions | Sort-Object -Property { [version]$_ }

$Versions | Sort-Object -Property { [version]$_ } -Descending
```

| Pipeline | First result | Last result |
| --- | --- | --- |
| Text ascending | 10.0.26200.10075 | 10.0.26200.9974 |
| Version ascending | 10.0.26200.6584 | 10.0.26200.10253 |
| Version descending | 10.0.26200.10253 | 10.0.26200.6584 |

## F · Retrieve the local version

**F1. Read and inspect.** `-Path` addresses the local machine registry hive. Confirm that the four numeric fields are present, including a valid UBR. `DisplayVersion` is a release label. Keep the label separate. If the registry read fails or a required field is missing, stop here and investigate.

```powershell
$RegPath = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
$OS = Get-ItemProperty -Path $RegPath

$OS | Select-Object DisplayVersion,
    CurrentMajorVersionNumber,
    CurrentMinorVersionNumber,
    CurrentBuild,
    UBR
```

**F2. Construct the object.** Supply major, minor, build and revision in that order. Verify that the display matches the values from F1. Run G with the object held in `$WindowsVersion`.

```powershell
$WindowsVersion = [version]::new(
    $OS.CurrentMajorVersionNumber,
    $OS.CurrentMinorVersionNumber,
    $OS.CurrentBuild,
    $OS.UBR
)

$WindowsVersion.ToString()
```

**F3. Compare the CIM view.** This independent read is optional for G. The recorded `Version` string ended at the build. Use F1 and F2 when you need the UBR.

```powershell
(Get-CimInstance Win32_OperatingSystem).Version
```

## G · Compare the Windows 11 25H2 sample minimum

**G1. Numeric comparison.** Run F1 and F2 first. Keep the sample minimum exactly as written to reproduce the video. `-ge` returns True for an equal or greater version, including some other releases.

```powershell
$MinimumVersion = [version]'10.0.26200.10248'
$WindowsVersion -ge $MinimumVersion
```

**G2. Guarded comparison.** Keep the two variables from F and G1. The `-ne` check diverts a different build before testing the minimum.

```powershell
if ($WindowsVersion.Build -ne $MinimumVersion.Build) {
    'Different OS build family.'
} elseif ($WindowsVersion -ge $MinimumVersion) {
    'Minimum version requirement satisfied.'
} else {
    'Below the specified minimum version.'
}
```

| Local version | G1 | G2 |
| --- | --- | --- |
| `10.0.26200.9974` | False | Below the specified minimum version. |
| `10.0.26200.10248` | True | Minimum version requirement satisfied. |
| `10.0.26300.9974` | True | Different OS build family. |

These are expected examples. Actual output depends on the computer. A matching build alone cannot identify the product or its update path. For example, the Windows 11 25H2 Hotpatch build `26200.10185` and the standard build `26200.10248` both appear on December 8, 2026. Consult [Microsoft’s release tables](https://learn.microsoft.com/en-us/windows/release-health/windows11-release-information) before selecting a threshold.