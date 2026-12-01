# Phase 0 (node): report what this PC has. Changes nothing.
$ErrorActionPreference = "SilentlyContinue"

$os   = Get-CimInstance Win32_OperatingSystem
$cpu  = Get-CimInstance Win32_Processor | Select-Object -First 1
$ram  = [math]::Round($os.TotalVisibleMemorySize / 1MB, 1)
$gpus = Get-CimInstance Win32_VideoController
$disk = Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Free -gt 0 }

"OS:            $($os.Caption) $($os.Version)"
"Architecture:  $env:PROCESSOR_ARCHITECTURE  ($($cpu.Name))"
"RAM:           $ram GB"
foreach ($g in $gpus) {
  # AdapterRAM caps at 4 GB in WMI; nvidia-smi is more honest when present.
  "GPU:           $($g.Name)"
}
if (Get-Command nvidia-smi) { nvidia-smi --query-gpu=name,memory.total --format=csv,noheader }
foreach ($d in $disk) { "Disk $($d.Name):        $([math]::Round($d.Free/1GB)) GB free" }

""
"Tools:"
foreach ($t in "tailscale","uv","node","git") {
  $c = Get-Command $t
  if ($c) { "  [ok]      $t  ($($c.Source))" } else { "  [missing] $t" }
}

""
"Sizing guide (4-bit models, plus room for cache and context):"
"  32 GB  -> up to about 14B comfortably, 27B tight"
"  64 GB  -> 27B to 32B comfortably"
"  128 GB -> 70B class, or 27B with long context and a draft model"
if ($env:PROCESSOR_ARCHITECTURE -eq "ARM64") {
  ""
  "ARM64 detected: confirm each tool has an ARM build. x64 Python under emulation"
  "runs Hindsight fine; WSL2 is the fallback if the embedded database will not start."
}
