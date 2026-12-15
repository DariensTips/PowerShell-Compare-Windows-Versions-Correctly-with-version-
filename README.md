<!--
Title: PowerShell: Compare Windows Versions Correctly with [version]
Author: Darien Hawkins
Channel: Darien's Tips
Purpose: Explain Windows version comparisons, inventory and the limits of a minimum check.
Source title-script: PSWINVERCOMP_Title-Script_20261214.txt
Preparation date: 2026-12-14
Tested environment (author): Windows PowerShell 5.1 and PowerShell 7.7.1 on Windows
Usage: Follow one section at a time. Run B before C and F before G.
Prerequisites: Local Windows session with registry and CIM read access for F and G.
Warnings: D includes intentional conversion errors. G checks a sample minimum only.
-->

# PowerShell: Compare Windows Versions Correctly with [version]

Watch on YouTube: https://www.youtube.com/watch?v=ejcrH2_DjWs

[Command reference](COMMAND_REFERENCE.md) · [PowerShell examples](PSWINVERCOMP.ps1)

**Which version is newer, `10.0.26200.9974` or `10.0.26200.10248`?** With these two strings, PowerShell puts the version ending in `10248` first in ascending order. Cast both operands to `[version]` and the larger revision sorts last, where you expect it.

This walkthrough follows the Darien’s Tips video. You’ll compare the same two values as text and as versions, sort seven real Windows 11 builds, read the local update revision and see exactly what a minimum-version check can tell you.

## Before you start

| What you need | Details |
| --- | --- |
| Shell | Darien Hawkins tested the examples in Windows PowerShell 5.1 and PowerShell 7.7.1 on Windows. |
| Computer | Use a local Windows session. B through E use sample data. F and G use the computer running PowerShell. |
| Access | A standard user can normally run the examples with read access to the local registry key and CIM class. Check local policy if access is restricted. |
| Scope | The Windows 11 examples cover 24H2, 25H2 and 26H2 release history. The sorting data and sample minimum use **25H2**. Windows Server 2025 supplies historical context. |
| Changes | These examples set session variables and read information. They do not modify the registry, install updates or contact remote computers. |

Open the PS1 in an editor and run selected examples. Use **B then C** in one session, try **D** and **E** independently, then run **F before G** on the computer you want to check. Section D includes three deliberate conversion errors. Use a fresh session if you already have variables with the same names.

The stated tests cover the two PowerShell versions. The release history below does not imply a separate test of every edition, OS build or servicing configuration.

## 00:00 · Where the fifth digit came from

In `10.0.26200.10248` the last number is the **Update Build Revision (UBR)**. It grew past 9999. The four components still have the same meaning.

| Major | Minor | Build | Revision (UBR) | Windows release in this example |
| ---: | ---: | ---: | ---: | --- |
| 10 | 0 | 26200 | 10248 | Windows 11, version 25H2 |

Microsoft lists these OS builds for the specified releases. The table shows the build and revision portions of each version.

| Windows 11 | Nov 10, 2026 security · KB5132061 | Nov 19 preview · KB5132057 | Dec 8 security · KB5135566 |
| --- | --- | --- | --- |
| 24H2 | 26100.9974 | Not included | 26100.10248 |
| 25H2 | 26200.9974 | 26200.10075 | 26200.10248 |
| 26H2 | 26300.9974 | 26300.10075 | 26300.10248 |

December was the first **security** release with five-digit revisions for these three Windows 11 versions. Devices on the November preview of 25H2 or 26H2 could already have five digits. Windows Server 2025 reached `26100.32230` on January 13, 2026 with KB5073379.

The versions are dated examples. For a current policy, look up the product and servicing route in [Windows 11 release information](https://learn.microsoft.com/en-us/windows/release-health/windows11-release-information) or [Windows Server release information](https://learn.microsoft.com/en-us/windows/release-health/windows-server-release-info).

## 00:53 · B. Compare the strings

```powershell
$Old = '10.0.26200.9974'
$New = '10.0.26200.10248'

$New -gt $Old

"$Old = $($Old.GetType().FullName)" ; "$New = $($New.GetType().FullName)"
```

The recording shows these results.

```text
False
10.0.26200.9974 = System.String
10.0.26200.10248 = System.String
```

Both operands of `-gt` are strings. The prefix `10.0.26200.` matches, then the `1` in `10248` sorts before the `9` in `9974`. PowerShell uses invariant culture for these string comparison operators. This example uses digits and periods. Avoid treating it as a general description of ordinal or byte-by-byte comparison for all text.

## 01:34 · C. Compare versions

Keep the variables from B. The type accelerator `[version]` names the .NET `System.Version` class.

```powershell
[version]$New -gt [version]$Old

"$New = $($New.GetType().FullName)" ; "$New = $(([version]$New).GetType().FullName)"

[version]$New
```

The comparison returns **True**. The next line reports `System.String` for `$New` and `System.Version` for the cast expression. The cast creates a value for the expression. The original variable still holds its string.

![PowerShell shows major 10, minor 0, build 26200 and revision 10248](images/Cast-to-Version.webp)

*The supplied console capture casts the literal value held in `$New`. The four output fields are the same.*

.NET compares major, minor, build and revision as integers, stopping at the first difference. Here both versions start with `10.0.26200`, so the decision comes down to **10248 versus 9974**.

- Cast both sides explicitly. When the operand types differ, PowerShell can convert the right operand to the type of the left. A string on the left can lead back to a text comparison.
- A parsed `System.Version` has two to four components. Each specified component is a nonnegative signed 32-bit integer, up to 2,147,483,647. An omitted build or revision is represented internally by `-1` and sorts before a specified zero. For a UBR check, supply all four components.
- Five digits have long fit within that range. Review fixed-width parsing, four-digit patterns, maximum values of 9999 and text sort keys in older scripts.

## 02:33 · D. Why a decimal point changes the question

**Run the next three lines individually. Each produces an expected conversion error.** A value with three period separators cannot be read as a single decimal, double or float.

```powershell
[decimal]'10.0.26200.10248'
[double]'10.0.26200.10248'
[float]'10.0.26200.10248'
```

Removing the first two fields makes the casts succeed. All three comparisons below return **False**.

```powershell
[decimal]'26200.10248' -gt [decimal]'26200.9974'
[double]'26200.10248' -gt [double]'26200.9974'
[float]'26200.10248' -gt [float]'26200.9974'
```

The integer parts are equal. As fractions, `0.10248` is smaller than `0.9974`. Even an exact decimal produces the wrong ordering for this purpose. Increasing floating-point precision cannot fix the interpretation. Comparing the UBR integers alone is valid once you have established that the preceding components match.

```powershell
[version]'10.0.26200.10248' -gt [version]'10.0.26200.9974'
```

The two complete versions compare as **True**.

## 03:09 · E. Sort inventory values

Create the array once. Each pipeline is a separate sort of that original array.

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

$Versions | Sort-Object

$Versions | Sort-Object -Property { [version]$_ }

$Versions | Sort-Object -Property { [version]$_ } -Descending
```

Every entry starts with `10.0.26200.`. Read the table left to right for the resulting revisions.

| Comparison key | Resulting revision order |
| --- | --- |
| String, ascending | 10075, 10248, 10253, 6584, 7628, 8117, 9974 |
| Version, ascending | 6584, 7628, 8117, 9974, 10075, 10248, 10253 |
| Version, descending | 10253, 10248, 10075, 9974, 8117, 7628, 6584 |

In `-Property { [version]$_ }`, `$_` is the current input string. The script block supplies a version object as the **sort key**. The pipeline still emits the original strings, and the array stays in its original order. The `-Descending` switch puts the highest version first. The cmdlet also supports culture settings for text sorts. A version key gives these components numeric meaning regardless of language-specific text ordering.

A useful spot check is the first row of a newest-first report. With these samples it should end in `10253`. A text sort in descending order would put `9974` first.

## 03:49 · F. Read the full local Windows version

First read the values. The key is under the local machine hive. `Select-Object` displays five properties, of which four contribute to the version.

```powershell
$RegPath = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
$OS = Get-ItemProperty -Path $RegPath

$OS | Select-Object DisplayVersion,
    CurrentMajorVersionNumber,
    CurrentMinorVersionNumber,
    CurrentBuild,
    UBR
```

| Registry value | Role |
| --- | --- |
| `DisplayVersion` | Human-readable release label such as `25H2`. Keep it for reports. |
| `CurrentMajorVersionNumber` | First integer, for example `10`. |
| `CurrentMinorVersionNumber` | Second integer, for example `0`. |
| `CurrentBuild` | Base build, for example `26200`. The constructor takes an integer here. |
| `UBR` | Revision, for example `10248`. |

**Check all four inputs before proceeding.** A missing registry value can be converted to zero or cause a failure. Treat missing or malformed data as unknown. Keep the release label out of the constructor.

```powershell
$WindowsVersion = [version]::new(
    $OS.CurrentMajorVersionNumber,
    $OS.CurrentMinorVersionNumber,
    $OS.CurrentBuild,
    $OS.UBR
)

$WindowsVersion.ToString()
```

`[version]::new(...)` constructs a version using those four values. `.ToString()` displays it in dotted form. Keep `$WindowsVersion` as a version object for the next step.

Compare that result with the local CIM query.

```powershell
(Get-CimInstance Win32_OperatingSystem).Version
```

In the demonstrated environment, `Win32_OperatingSystem.Version` omitted the UBR. For example, a machine at `10.0.26200.10248` can report `10.0.26200` here. Microsoft documents a `Version` string and a `BuildNumber` string, with no separate UBR property on this class. Check the actual result on your computer. The registry supplies the revision used here.

## 04:25 · G. Check a specified minimum

Run F first and **confirm the product, release and servicing method**. This example uses the December 8, 2026 standard cumulative update for Windows 11 25H2.

```powershell
$MinimumVersion = [version]'10.0.26200.10248'
$WindowsVersion -ge $MinimumVersion
```

`-ge` includes equality. The result answers a numeric question. For example, `10.0.26300.9974` is greater than `10.0.26200.10248` because `26300` is greater than `26200`. That machine belongs to a different build family.

The next example checks the base build first.

```powershell
if ($WindowsVersion.Build -ne $MinimumVersion.Build) {
    'Different OS build family.'
} elseif ($WindowsVersion -ge $MinimumVersion) {
    'Minimum version requirement satisfied.'
} else {
    'Below the specified minimum version.'
}
```

| Illustrative local version | Bare `-ge` | Message from the guarded example |
| --- | --- | --- |
| `10.0.26200.9974` | False | Below the specified minimum version. |
| `10.0.26200.10248` | True | Minimum version requirement satisfied. |
| `10.0.26200.10253` | True | Minimum version requirement satisfied. |
| `10.0.26300.9974` | True | Different OS build family. |
| `10.0.26200.10185` | False | Below the specified minimum version. |

**Why the last row matters.** Microsoft lists `26200.10185` for the [December 8 Windows 11 25H2 Hotpatch (KB5135659)](https://support.microsoft.com/help/5135659). The same date’s standard update was `26200.10248`. Both have build `26200`. A Hotpatch device can fail this particular minimum even after receiving its applicable December update. Use the correct servicing history to evaluate it.

The `.Build` test alone cannot identify a product. Windows 11 24H2 and Windows Server 2025, for example, share the base build `26100`. The example does not inspect product identity, edition, deployment policy, Hotpatch eligibility or installed KBs.

## 04:58 · Operational Mindset

Keep structured values for comparisons and format them for display afterward. When an inventory crosses a revision boundary, include several four- and five-digit test cases. Decide separately which release and servicing policy apply to each computer.

### Values to keep or change

- **Reproduce the video.** Keep `$Old`, `$New`, all seven array entries and the sample `$MinimumVersion` unchanged. No usernames, domain names or remote addresses are required. The path in the screenshot is a shell prompt.
- **Inventory a local computer.** Keep `$RegPath` as shown. The reported values come from that machine. Run F again if you switch sessions or computers.
- **Apply your own policy.** Choose the applicable build and revision from the release history. Replace the whole four-component minimum only after scoping the target group. Treat incomplete evidence as a separate result. The demonstration does not automate those policy decisions.

### Troubleshooting

| Symptom | Check |
| --- | --- |
| The comparison still gives the string result | Inspect both types before comparing. Cast both operands and keep them as versions until the display step. |
| A conversion fails in C or E | Look for a release label, incomplete inventory record, extra delimiter, negative value or overflowing component. Check four numeric components for a full OS version. |
| A conversion fails at 02:33 | The first three conversions are deliberate failures. Continue with the next example separately. |
| An inventory still sorts as text | Confirm the sort key casts the version field. A CSV import may have restored strings. |
| The registry or CIM query fails | Confirm the local Windows provider, key, class and read permissions. Follow local access policy. |
| CIM shows only three components | Compare against the registry values in F. A missing revision cannot establish the update level. |
| The returned version looks stale | Refresh F in the same session. Check the device and whether a servicing operation is pending. |
| A patched device appears below the minimum | Check the product, release, servicing method and applicable update history before acting. |

## Official references

### Windows releases and updates

- [Windows release health message center](https://learn.microsoft.com/en-us/windows/release-health/windows-message-center)
- [Windows 11 release information, including Hotpatch](https://learn.microsoft.com/en-us/windows/release-health/windows11-release-information)
- [Windows Server release information](https://learn.microsoft.com/en-us/windows/release-health/windows-server-release-info)
- [KB5073379 · Windows Server 2025 · January 13, 2026](https://support.microsoft.com/help/5073379)
- [KB5132061 · Windows 11 · November 10, 2026](https://support.microsoft.com/help/5132061)
- [KB5132057 · Windows 11 preview · November 19, 2026](https://support.microsoft.com/help/5132057)
- [KB5135566 · Windows 11 · December 8, 2026](https://support.microsoft.com/help/5135566)
- [KB5135659 · Windows 11 Hotpatch · December 8, 2026](https://support.microsoft.com/help/5135659)
- [Windows Hotpatch updates and baseline requirements](https://learn.microsoft.com/en-us/windows/deployment/windows-autopatch/manage/windows-autopatch-hotpatch-updates)

### PowerShell and .NET

- [PowerShell comparison operators](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_comparison_operators)
- [PowerShell type conversion](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_type_conversion)
- [PowerShell type accelerators](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_type_accelerators)
- [System.Version](https://learn.microsoft.com/en-us/dotnet/api/system.version)
- [Version constructors and parsing limits](https://learn.microsoft.com/en-us/dotnet/api/system.version.-ctor)
- [Version.CompareTo](https://learn.microsoft.com/en-us/dotnet/api/system.version.compareto)
- [Floating-point and decimal numeric types](https://learn.microsoft.com/en-us/dotnet/csharp/language-reference/builtin-types/floating-point-numeric-types)
- [Sort-Object](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.utility/sort-object)
- [PowerShell 7.7.1 release](https://github.com/PowerShell/PowerShell/releases/tag/v7.7.1)

### Local Windows inventory

- [Get-ItemProperty](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/get-itemproperty)
- [Windows deployment guidance for the UBR registry value](https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/oem-deployment-of-windows-desktop-editions)
- [Select-Object](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.utility/select-object)
- [Get-CimInstance](https://learn.microsoft.com/en-us/powershell/module/cimcmdlets/get-ciminstance)
- [Win32_OperatingSystem properties](https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-operatingsystem)

## About this walkthrough

Darien Hawkins · [Darien’s Tips](https://www.youtube.com/@darienstips9409)

The sample threshold illustrates a comparison for one release and update path. Validate your own update policy and inventory data before making deployment or compliance decisions.
