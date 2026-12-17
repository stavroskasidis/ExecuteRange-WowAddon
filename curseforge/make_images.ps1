# Renders the project page images in image-src\ to PNG with headless Chrome (or Edge):
#   logo.png                              512x512    project avatar
#   logo_icon.png                         64x64      the same, small
#   screenshots\02-closeup.png            1920x1080  what the addon does, made of crops of 01-hammer-of-wrath.png
#   screenshots\03-default-alerts.png     1920x1080  each class's default alert (needs the git-ignored textures\ previews)
# The sources load Cinzel and Marcellus from Google Fonts, so this needs a network connection.
$ErrorActionPreference = 'Stop'

$browser = @(
	"$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
	"${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
	"${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
) | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $browser) { throw 'Chrome or Edge not found' }

$images = @(
	@{ Name = 'logo';    Width = 512;  Height = 512; Scale = 1;     Target = 'logo.png' },
	@{ Name = 'logo';    Width = 512;  Height = 512; Scale = 0.125; Target = 'logo_icon.png' },
	@{ Name = 'closeup'; Width = 1280; Height = 720; Scale = 1.5;   Target = 'screenshots\02-closeup.png' }
)
if (Test-Path (Join-Path $PSScriptRoot '..\textures')) {
	$images += @{ Name = 'alerts'; Width = 1280; Height = 720; Scale = 1.5; Target = 'screenshots\03-default-alerts.png' }
} else {
	Write-Warning 'No textures\ folder: 03-default-alerts.png is left as it is'
}

foreach ($image in $images) {
	$source = Join-Path $PSScriptRoot "image-src\$($image.Name).html"
	$target = Join-Path $PSScriptRoot $image.Target
	Remove-Item $target -ErrorAction SilentlyContinue
	$url = ([System.Uri]$source).AbsoluteUri
	# A throwaway profile, so a running browser does not swallow the call; the time budget lets the web fonts load.
	$profileDir = Join-Path ([System.IO.Path]::GetTempPath()) "executerange-images-$([guid]::NewGuid())"
	& $browser --headless=new --disable-gpu --hide-scrollbars --user-data-dir="$profileDir" `
		--force-device-scale-factor=$($image.Scale.ToString([cultureinfo]::InvariantCulture)) `
		--default-background-color=00000000 --window-size="$($image.Width),$($image.Height)" `
		--virtual-time-budget=10000 --screenshot="$target" $url 2>$null | Out-Null
	Remove-Item -Recurse -Force $profileDir -ErrorAction SilentlyContinue
	if (-not (Test-Path $target)) { throw "Rendering $($image.Target) failed" }
	Write-Host $target
}
