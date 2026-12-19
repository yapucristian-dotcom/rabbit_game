$rate = 22050

function Write-Wav([string]$path, [double[]]$samples) {
  $dataSize = $samples.Length * 2
  $stream = [System.IO.File]::Create($path)
  $writer = New-Object System.IO.BinaryWriter $stream
  $writer.Write([System.Text.Encoding]::ASCII.GetBytes('RIFF'))
  $writer.Write([int](36 + $dataSize))
  $writer.Write([System.Text.Encoding]::ASCII.GetBytes('WAVE'))
  $writer.Write([System.Text.Encoding]::ASCII.GetBytes('fmt '))
  $writer.Write([int]16)
  $writer.Write([int16]1)
  $writer.Write([int16]1)
  $writer.Write([int]$rate)
  $writer.Write([int]($rate * 2))
  $writer.Write([int16]2)
  $writer.Write([int16]16)
  $writer.Write([System.Text.Encoding]::ASCII.GetBytes('data'))
  $writer.Write([int]$dataSize)
  foreach ($sample in $samples) {
    $clamped = [Math]::Max(-1.0, [Math]::Min(1.0, $sample))
    $writer.Write([int16]([Math]::Round($clamped * 28000)))
  }
  $writer.Close()
}

function Tone([double]$freq, [double]$seconds, [double]$volume) {
  $count = [int]($rate * $seconds)
  $samples = New-Object double[] $count
  for ($i = 0; $i -lt $count; $i++) {
    $t = $i / $rate
    $env = 1.0
    $attack = [Math]::Min(1.0, $i / ($rate * 0.01))
    $release = [Math]::Min(1.0, ($count - $i) / ($rate * 0.04))
    $env = $attack * $release
    $samples[$i] = [Math]::Sin(2 * [Math]::PI * $freq * $t) * $volume * $env
  }
  return $samples
}

function Join-Tones([object[]]$parts) {
  $list = New-Object System.Collections.Generic.List[double]
  foreach ($part in $parts) {
    foreach ($sample in $part) { $list.Add($sample) }
  }
  return $list.ToArray()
}

$audio = Join-Path $PSScriptRoot '..\assets\audio'
New-Item -ItemType Directory -Force -Path $audio | Out-Null

Write-Wav (Join-Path $audio 'sfx_tap.wav') (Tone 660 0.08 0.35)
Write-Wav (Join-Path $audio 'sfx_captura.wav') (Join-Tones @((Tone 523 0.08 0.4), (Tone 784 0.12 0.4)))
Write-Wav (Join-Path $audio 'sfx_item.wav') (Join-Tones @((Tone 880 0.07 0.35), (Tone 1174 0.1 0.35)))
Write-Wav (Join-Path $audio 'sfx_golpe.wav') (Join-Tones @((Tone 988 0.07 0.78), (Tone 740 0.07 0.72), (Tone 988 0.1 0.8)))
Write-Wav (Join-Path $audio 'sfx_ganar.wav') (Join-Tones @((Tone 523 0.1 0.4), (Tone 659 0.1 0.4), (Tone 784 0.18 0.4)))
Write-Wav (Join-Path $audio 'sfx_perder.wav') (Join-Tones @((Tone 392 0.12 0.4), (Tone 330 0.12 0.35), (Tone 262 0.2 0.35)))
Write-Output 'audio listo'
